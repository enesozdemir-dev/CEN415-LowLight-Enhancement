"""Download the third-party parts needed by run_retinexformer.py.

- Official Retinexformer code (Cai et al., ICCV 2023), unmodified:
  https://github.com/caiyuanhao1998/Retinexformer  -> third_party/Retinexformer-master/
- Official pre-trained LOL-v1 weights:
  https://huggingface.co/CaiYuanhao/Retinexformer   -> weights/LOL_v1.pth

Own code (Enes Ozdemir).
"""
import io
import urllib.request
import zipfile
from pathlib import Path

from huggingface_hub import hf_hub_download

HERE = Path(__file__).resolve().parent
REPO_ZIP = "https://codeload.github.com/caiyuanhao1998/Retinexformer/zip/refs/heads/master"

if not (HERE / "third_party" / "Retinexformer-master").exists():
    print("Downloading Retinexformer code ...")
    data = urllib.request.urlopen(REPO_ZIP).read()
    zipfile.ZipFile(io.BytesIO(data)).extractall(HERE / "third_party")

print("Downloading LOL_v1.pth ...")
print(hf_hub_download("CaiYuanhao/Retinexformer", "LOL_v1.pth", local_dir=HERE / "weights"))
print("Done.")
