# mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition

[![Release](https://img.shields.io/badge/Release-sample--v1.0.0-blue)](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0)
[![Categories](https://img.shields.io/badge/Gesture%20Categories-60-brightgreen)](#dataset-overview)
[![License](https://img.shields.io/badge/License-MIT%20%2F%20CC%20BY--NC%204.0-orange)](LICENSE)

Official public repository for **"mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition"** (*IEEE Transactions on Human-Machine Systems*, under revision).

---

## Repository Structure

| Folder / File | Description |
| :--- | :--- |
| [`Data acquisition and preprocessing/`](Data%20acquisition%20and%20preprocessing/) | Full technical documentation ([`README.md`](Data%20acquisition%20and%20preprocessing/README.md), [`Data_Preprocessing_Pipeline.pdf`](Data%20acquisition%20and%20preprocessing/Data_Preprocessing_Pipeline.pdf)) and core MATLAB preprocessing scripts ([`code/`](Data%20acquisition%20and%20preprocessing/code/)) covering radar configuration, acquisition protocol, signal processing, 2D CA-CFAR segmentation, three-stage invalid data removal, and alignment. |
| [`Sample distribution/`](Sample%20distribution/) | Exact dataset sample distribution across participants (35 volunteers, 28M/7F, 63,000 raw → 60,000 valid), all 60 gesture categories across 3 series, and evaluation splits ([`README.md`](Sample%20distribution/README.md), [`Sample_Distribution.pdf`](Sample%20distribution/Sample_Distribution.pdf)). |
| [`Real-world experiments/`](Real-world%20experiments/) | English-subtitled real-world demonstration videos: **Demo (Current Work)** ([`fine_grained_current_work_demo.mp4`](Real-world%20experiments/fine_grained_current_work_demo.mp4), fine-grained `OK`/`W`/`H` recognition) and **Demo (Next-Step Work)** ([`few_shot_next_step_demo.mp4`](Real-world%20experiments/few_shot_next_step_demo.mp4), 5-way/5-shot few-shot extension). |
| [`Dataset and networks/dataset/`](Dataset%20and%20networks/dataset/) | 5-subject public sample dataset metadata, direct release links, and verification script ([`verify_sample_dataset.py`](Dataset%20and%20networks/dataset/verify_sample_dataset.py)). |
| [`Dataset and networks/networks/`](Dataset%20and%20networks/networks/) | Clean PyTorch implementations of reproduced baseline networks (`RadarResNet`, `ResNetLSTM`, `CNN3DLSTM`, `CNNTCN`, `Res3DTENet`). |
| **[GitHub Release `sample-v1.0.0`](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0)** | **Preprocessed 5-subject sample dataset** (`S01`–`S05`, **2,888 unique samples**, all **60/60 categories** covered per subject). |

---

## Data Acquisition & Preprocessing Summary (5-Point Reference)

| Aspect | Specification in mmFingesture | Documentation | Reference Code |
| :--- | :--- | :---: | :--- |
| **Number of Repeated Acquisitions** | **3 rounds × 10 repetitions/round × 60 categories × 35 participants = 63,000 raw samples** (1,050/category); after three-stage invalid data removal, **60,000 valid samples** are retained in total (~1,000/category and ~1,714/participant on average) | [Section 3.1](Data%20acquisition%20and%20preprocessing/README.md#31-number-of-repeated-acquisitions) | [`preprocess_single_session.m`](Data%20acquisition%20and%20preprocessing/code/preprocess_single_session.m) |
| **Acquisition Duration** | Frame period **80 ms (12.5 Hz)**; **~2.0 s (~25 frames)** per gesture; **20–25 s (250–310 frames)** per 10-repetition session; valid segmented clips span **16–39 frames (1.28–3.12 s)** | [Section 3.2](Data%20acquisition%20and%20preprocessing/README.md#32-acquisition-duration) | [`ConfigureParameter_128.m`](Data%20acquisition%20and%20preprocessing/code/ConfigureParameter_128.m) |
| **Data Segmentation** | Micro-Doppler-guided **zero-Doppler quiescent-interval detection** on 2D CA-CFAR maps (`Tr=8, Td=4, Gr=4, Gd=2, P_fa=1e-6`), with **two-stage gap recovery** (midpoint search for gaps > 35 frames + relaxed scan when ≤ 9 boundaries) | [Section 5.1](Data%20acquisition%20and%20preprocessing/README.md#51-data-segmentation-micro-doppler-guided-quiescent-interval-algorithm) | [`CFAR_2D.m`](Data%20acquisition%20and%20preprocessing/code/CFAR_2D.m), [`detectMicroDopplerIntervals.m`](Data%20acquisition%20and%20preprocessing/code/detectMicroDopplerIntervals.m) |
| **Invalid Data Removal** | **Three-stage QC:** (1) binary frame-size integrity check (`256×128×3×4×2` `int16`/frame), (2) automatic duration filtering (rejects ≤ 15 or ≥ 40 frames), (3) diagnostic visual inspection + automated tensor validation | [Section 5.2](Data%20acquisition%20and%20preprocessing/README.md#52-invalid-data-removal-three-stage-quality-control) | [`readDCA1000.m`](Data%20acquisition%20and%20preprocessing/code/readDCA1000.m), [`preprocess_single_session.m`](Data%20acquisition%20and%20preprocessing/code/preprocess_single_session.m) |
| **Data Alignment** | Spatial ROI (**25 range bins**, 0–1.13 m; **−60° to +60°**, 121 bins symmetrically zero-padded `+3/+4` to **128**); synchronous RAM/ATM slicing; temporal alignment to **T = 25 frames** (tail zero-padding / truncation); dB scale preserved | [Section 5.3](Data%20acquisition%20and%20preprocessing/README.md#53-data-alignment-spatial-cross-modal-and-temporal-standardization) | [`preprocess_single_session.m`](Data%20acquisition%20and%20preprocessing/code/preprocess_single_session.m) |

![End-to-End Preprocessing Pipeline on Real Radar Data](Data%20acquisition%20and%20preprocessing/assets/preprocessing_pipeline_illustration.png)

*End-to-end illustration of micro-Doppler-guided quiescent-interval segmentation, invalid-clip rejection, Capon ATM slicing, and RAT/ATM alignment on a real 10-repetition recording (CSL gesture "W", 250 frames = 20.0 s). Full details are provided in [`Data_Preprocessing_Pipeline.pdf`](Data%20acquisition%20and%20preprocessing/Data_Preprocessing_Pipeline.pdf).*

---

## Dataset Overview

- **Radar Platform:** TI IWR-1443 (77 GHz FMCW, 3 TX / 4 RX TDM-MIMO, 8-element virtual azimuth ULA) + DCA1000 capture card
- **Full Dataset Scale:** **63,000 raw acquisitions** (`3 rounds × 10 repetitions/round × 60 categories × 35 participants`) refined via three-stage invalid data removal to **60,000 valid samples** across **60 fine-grained gesture categories** (approximately 1,000 valid samples/category on average) from **35 participants** (28 males, 7 females; 4:1 male-to-female ratio; ~1,714 valid samples/participant on average)
- **Gesture Taxonomy (60 Categories):**
  - **Numeric & Symbolic (20):** Numbers 0–9, Finger Heart, Thumbs Up, OK, Stop, Come Here, Fist Bump, Pinky Promise, Talking, Rock, Call
  - **Chinese Sign Language (CSL) Alphabet (30):** Letters A–Z, Pinyin ZH, CH, SH, NG
  - **Single-Finger Micro-Operations (10):** Tap, Double Tap, Roll (CW, CCW), Directional Swipes (Up, Down, Left, Right), Poke, Knock
- **Standardized Dual-Modality Representations (Logarithmic dB Power Scale):**
  - **Range-Angle-Time (RAT) Cube (`"ram"`):** Denoted as `25 × 128 × 25` (`Range × Angle × Time`) in the paper; stored as `float32` tensor with shape `(25, 25, 128)` — `(Time, Range, Angle)`
  - **Angle-Time Map (ATM) (`"atm"`):** Denoted as `128 × 25` (`Angle × Time`); stored as `float32` tensor with shape `(128, 25)` — `(Angle, Time)`

---

## Public 5-Subject Sample Dataset (`sample-v1.0.0`)

To enable immediate verification during peer review, we publicly release the preprocessed RAT + ATM dataset for **5 anonymized subjects (`S01`–`S05`)** under [Releases (`sample-v1.0.0`)](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0). Every subject covers all **60/60 gesture categories**, with **2,888 unique samples** in total (zero duplicate hashes, zero `NaN`/`Inf` values, and zero local paths).

| File | Size (MB) | Samples | Categories | SHA-256 |
| :--- | :---: | :---: | :---: | :--- |
| [`mmFingesture_S01.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S01.pkl.gz) | 88.59 | 591 | 60/60 | `4957e56419a72d856b4e0f81c32380965338063d6e38415d62abb78e942ea155` |
| [`mmFingesture_S02.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S02.pkl.gz) | 85.93 | 567 | 60/60 | `c0c81f5dc1c10f1b980fd19332e7eec7f171b08d961d24223ef63766f8126288` |
| [`mmFingesture_S03.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S03.pkl.gz) | 86.48 | 583 | 60/60 | `21de5eeb224996098b7688d2cea8f8627806744ab99a4f5686004c10b4d7f14c` |
| [`mmFingesture_S04.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S04.pkl.gz) | 85.74 | 574 | 60/60 | `165507d4221934cb2b0d9d3c9a15eeda07ac67378387b952f690fc19c25470d3` |
| [`mmFingesture_S05.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S05.pkl.gz) | 86.33 | 573 | 60/60 | `c138edb6d82728ea14bdfd545215774b54234618b8a43b1bdb84683d908729eb` |

### Quick Start: Loading & Verification

```python
import gzip
import pickle

with gzip.open("mmFingesture_S01.pkl.gz", "rb") as f:
    samples = pickle.load(f)

sample = samples[0]
print("Subject:", sample["subject_id"], "| Sample ID:", sample["sample_id"])
print("Label:", sample["label"], "| Class:", sample["class_name"])
print("RAT shape:", sample["features"]["ram"].shape)  # (25, 25, 128) float32
print("ATM shape:", sample["features"]["atm"].shape)  # (128, 25) float32
```

To verify all downloaded files automatically:

```bash
python "Dataset and networks/dataset/verify_sample_dataset.py" --data-dir /path/to/downloaded_files
```

---

## Release Plan

- **Available Now:** Data acquisition & preprocessing documentation (Markdown + PDF), sample distribution documentation (`Sample distribution/`, Markdown + PDF), core MATLAB preprocessing reference scripts (`code/`), English-subtitled real-world demonstration videos (Current Work & Next-Step Work), 5-subject preprocessed sample dataset (`sample-v1.0.0`, 2,888 samples across all 60 categories), verification script, and reproduced baseline network architectures.
- **Upon Paper Acceptance:** The complete 35-participant mmFingesture dataset (60,000 samples), the proposed ACDA-Net architecture, and full training/evaluation scripts will be publicly released in this repository.

---

## Citation

```bibtex
@article{han2026mmfingesture,
  title   = {mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition},
  author  = {Han, Jiusheng and Han, Junyu and Gao, Yuhong and Huang, Jiahao and Huang, Nianchang and Cao, Yunhe and Yeo, Tat-Soon},
  journal = {IEEE Transactions on Human-Machine Systems},
  year    = {2026},
  note    = {Under Revision}
}
```

---

## License

- Source code and documentation in this repository are released under the **MIT License**.
- The mmFingesture dataset (sample release and future full release) is provided for **non-commercial academic research** under **CC BY-NC 4.0**.
