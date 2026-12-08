"""Retinexformer inference on LOL-v1 eval15 (CPU, no BasicSR install needed).

Third-party: the network definition (third_party/Retinexformer-master/basicsr/
models/archs/RetinexFormer_arch.py) and the pre-trained weights (weights/LOL_v1.pth)
are the official, unmodified release of Cai et al., ICCV 2023
(https://github.com/caiyuanhao1998/Retinexformer, https://huggingface.co/CaiYuanhao/Retinexformer).

Own code (Enes Ozdemir): this script - loading the model on CPU, reflect padding to a
multiple of 4 (same as the official test script), timing, and writing outputs and the
mean runtime where the MATLAB evaluation (evaluate_all.m) picks them up.

Usage (from CEN415_LowLight):
    retinexformer\\.venv\\Scripts\\python.exe retinexformer\\run_retinexformer.py
    # unpaired sets (DICM / LIME), no ground truth:
    retinexformer\\.venv\\Scripts\\python.exe retinexformer\\run_retinexformer.py ^
        --in data\\Unpaired\\DICM --out results_unpaired\\DICM\\Retinexformer ^
        --runtime results_unpaired\\DICM\\runtime_retinexformer.csv
"""
import argparse
import csv
import importlib.util
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn.functional as F
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
ARCH = HERE / "third_party" / "Retinexformer-master" / "basicsr" / "models" / "archs" / "RetinexFormer_arch.py"
WEIGHTS = HERE / "weights" / "LOL_v1.pth"
LOW_DIR = ROOT / "data" / "LOL" / "eval15" / "low"
OUT_DIR = ROOT / "results" / "Retinexformer"
FACTOR = 4


def load_model():
    spec = importlib.util.spec_from_file_location("retinexformer_arch", ARCH)
    arch = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(arch)
    # hyper-parameters from Options/RetinexFormer_LOL_v1.yml
    model = arch.RetinexFormer(in_channels=3, out_channels=3, n_feat=40, stage=1, num_blocks=[1, 2, 2])
    ckpt = torch.load(WEIGHTS, map_location="cpu")
    model.load_state_dict(ckpt["params"])
    return model.eval()


def enhance(model, img):
    x = torch.from_numpy(img).permute(2, 0, 1).unsqueeze(0)
    h, w = x.shape[2:]
    x = F.pad(x, (0, (-w) % FACTOR, 0, (-h) % FACTOR), mode="reflect")
    y = model(x)[:, :, :h, :w]
    return torch.clamp(y, 0, 1)[0].permute(1, 2, 0).numpy()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", type=Path, default=LOW_DIR)
    ap.add_argument("--out", type=Path, default=OUT_DIR)
    ap.add_argument("--runtime", type=Path, default=ROOT / "results" / "runtime_retinexformer.csv")
    args = ap.parse_args()

    args.out.mkdir(parents=True, exist_ok=True)
    files = sorted(args.inp.glob("*.png"))
    assert files, f"No images in {args.inp}"
    model = load_model()
    torch.set_grad_enabled(False)

    read = lambda p: np.asarray(Image.open(p).convert("RGB"), dtype=np.float32) / 255.0
    enhance(model, read(files[0]))  # warm-up, not timed

    times = []
    for p in files:
        img = read(p)
        t0 = time.perf_counter()
        out = enhance(model, img)
        times.append(time.perf_counter() - t0)
        Image.fromarray(np.round(out * 255).astype(np.uint8)).save(args.out / p.name)
        print(f"{p.name:>8}  {times[-1]:.3f} s")

    mean_t = sum(times) / len(times)
    args.runtime.parent.mkdir(parents=True, exist_ok=True)
    with open(args.runtime, "w", newline="") as f:
        csv.writer(f).writerows([["Method", "Runtime_s"], ["Retinexformer", mean_t]])
    print(f"Retinexformer: {len(files)} images, {mean_t:.3f} s/image (CPU, {torch.get_num_threads()} threads)")


if __name__ == "__main__":
    main()
