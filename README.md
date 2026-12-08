# Low-Light Image Enhancement: Benchmarking Retinexformer Against Classical Techniques

CEN 415 Image Processing — Course Project (Fall 2026–2027), Maltepe University — Enes Özdemir

Reference paper: Y. Cai, H. Bian, J. Lin, H. Wang, R. Timofte, and Y. Zhang,
“Retinexformer: One-stage Retinex-based Transformer for Low-light Image Enhancement,”
in *Proc. IEEE/CVF Int. Conf. Comput. Vis. (ICCV)*, 2023, pp. 12504–12513.

The project compares six classical enhancement methods from the CEN 415 lectures with the
pre-trained Retinexformer model, on the paired LOL-v1 test set (PSNR, SSIM, runtime) and on
real unpaired night photos from LIME and DICM (NIQE, BRISQUE).

## Results

LOL-v1 test set (15 images, mean). Runtime per image on CPU.

| Method | PSNR (dB) ↑ | SSIM ↑ | Runtime (s) |
|---|---|---|---|
| Input (no enhancement) | 7.77 | 0.196 | – |
| HE_RGB | 14.80 | 0.385 | 0.007 |
| HE | 15.47 | 0.382 | 0.013 |
| CLAHE | 9.77 | 0.414 | 0.076 |
| Gamma | 14.59 | 0.620 | 0.010 |
| MSR | 14.78 | 0.390 | 0.039 |
| Homomorphic | 13.95 | 0.425 | 0.044 |
| **Retinexformer** | **25.15** | **0.844** | 1.546 |

The paper reports 25.16 dB / 0.845 for Retinexformer on LOL-v1, so the result is reproduced.
Unpaired results (NIQE / BRISQUE): `results_unpaired/summary_unpaired.csv`.
Figures: `figures/`.

## Methods

| Method | Idea | Course week | File |
|---|---|---|---|
| HE_RGB | Histogram equalization per R, G, B channel (color-shift baseline) | W1, W2 | `methods/enh_he_rgb.m` |
| HE | Histogram equalization on the HSV V channel | W1, W2 | `methods/enh_he.m` |
| CLAHE | Contrast-limited adaptive HE on the L channel of CIE Lab | W1, W2 | `methods/enh_clahe.m` |
| Gamma | Power-law transform s = r^0.4 | W2 | `methods/enh_gamma.m` |
| MSR | Multi-Scale Retinex (Gaussian illumination estimate) | W3 | `methods/enh_msr.m` |
| Homomorphic | Log + frequency-domain high-emphasis filter | W4 | `methods/enh_homomorphic.m` |
| Retinexformer | Pre-trained transformer (third party, inference only) | W11 | `retinexformer/run_retinexformer.py` |

## Repository layout

```
run_all.m                 LOL-v1: classical methods, PSNR/SSIM/runtime, figures
run_unpaired.m            LIME/DICM: classical methods, NIQE/BRISQUE, figures
run_classical.m           applies the methods and measures runtime
evaluate_all.m            PSNR / SSIM tables and bar chart
make_figures.m            comparison and histogram figures
get_methods.m             list of classical methods (shared)
methods/                  one file per enhancement method
retinexformer/            Python inference script and download helper
results/, results_unpaired/   CSV tables (enhanced images are generated, not stored)
figures/                  figures used in the slides and the report
data/                     datasets (not included, see below)
```

## How to run

1. **MATLAB** R2021a or newer with **Image Processing Toolbox**.
2. **Data** (not redistributed here):
   - LOL-v1: download it from the link in the Retinexformer README
     (https://github.com/caiyuanhao1998/Retinexformer, “LOL-v1”). Copy `LOLv1/Test/input/*.png` to
     `data/LOL/eval15/low/` and `LOLv1/Test/target/*.png` to `data/LOL/eval15/high/`.
   - LIME and DICM: copy the images from `Zero-DCE_code/data/test_data/{LIME,DICM}` of
     https://github.com/Li-Chongyi/Zero-DCE to `data/Unpaired/{LIME,DICM}/` as PNG, with the longest
     side at most 960 px.
3. **Retinexformer** (Python 3.12, CPU is enough):
   ```
   python -m venv retinexformer\.venv
   retinexformer\.venv\Scripts\python -m pip install -r retinexformer\requirements.txt
   retinexformer\.venv\Scripts\python retinexformer\download_third_party.py
   retinexformer\.venv\Scripts\python retinexformer\run_retinexformer.py
   ```
   For the unpaired sets, once per set (`LIME`, `DICM`):
   ```
   retinexformer\.venv\Scripts\python retinexformer\run_retinexformer.py --in data\Unpaired\LIME --out results_unpaired\LIME\Retinexformer --runtime results_unpaired\LIME\runtime_retinexformer.csv
   ```
4. In MATLAB, in this folder: `run_all`, then `run_unpaired`.

## Third-party code

All MATLAB files and the Python scripts in `retinexformer/` are my own code.
The Retinexformer network and its pre-trained LOL-v1 weights are the authors’ official,
unmodified release (https://github.com/caiyuanhao1998/Retinexformer,
https://huggingface.co/CaiYuanhao/Retinexformer); `download_third_party.py` fetches them and
`run_retinexformer.py` only runs inference with them.

## Statement of AI usage

Generative AI (Claude, Anthropic) was used to help write and debug the code, to prepare figures
and the presentation, and for writing assistance. All results were produced by running the code
in this repository and were checked by the author.
