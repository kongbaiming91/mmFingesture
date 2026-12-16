# mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition

[![Release](https://img.shields.io/badge/Release-sample--v1.0.0-blue)](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0)
[![Classes](https://img.shields.io/badge/Gesture%20Classes-60-brightgreen)](#dataset-overview)
[![License](https://img.shields.io/badge/License-MIT%20%2F%20CC%20BY--NC%204.0-orange)](LICENSE)

Official public repository for **"mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition"** (*IEEE Transactions on Human-Machine Systems*, under revision).

---

## Repository Structure

| Folder / File | Description |
| :--- | :--- |
| [`Data acquisition and preprocessing/`](Data%20acquisition%20and%20preprocessing/) | Complete technical documentation ([`Data_Preprocessing_Pipeline.pdf`](Data%20acquisition%20and%20preprocessing/Data_Preprocessing_Pipeline.pdf)) detailing radar parameters, acquisition protocol, signal processing, 2D CA-CFAR segmentation, quality control, alignment, and real-data visualization. |
| [`Real-world experiments/`](Real-world%20experiments/) | Real-world gesture demonstration video ([`gesture_demo.mp4`](Real-world%20experiments/gesture_demo.mp4)) and related experimental materials. |
| [`Dataset and networks/dataset/`](Dataset%20and%20networks/dataset/) | 5-subject public sample dataset metadata, direct release links, and verification script ([`verify_sample_dataset.py`](Dataset%20and%20networks/dataset/verify_sample_dataset.py)). |
| [`Dataset and networks/networks/`](Dataset%20and%20networks/networks/) | Clean PyTorch implementations of reproduced baseline networks (`RadarResNet`, `ResNetLSTM`, `CNN3DLSTM`, `CNNTCN`, `Res3DTENet`). |
| **[GitHub Release `sample-v1.0.0`](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0)** | **Preprocessed 5-subject sample dataset** (`S01`–`S05`, **2,888 unique samples**, all **60/60 classes** covered per subject). |

---

## Dataset Overview

- **Radar Platform:** TI IWR-1443 (77 GHz FMCW, 3 TX / 4 RX TDM-MIMO) + DCA1000 capture card
- **Full Dataset Scale:** **60,000 valid samples** across **60 fine-grained gesture classes** (1,000 samples/class) from **35 participants**
- **Gesture Taxonomy (60 Classes):**
  - **Numeric & Symbolic (20):** Numbers 0–9, Finger Heart, Thumbs Up, OK, Stop, Come Here, Fist Bump, Pinky Promise, Talking, Rock, Call
  - **Chinese Sign Language (CSL) Alphabet (30):** Letters A–Z, Pinyin ZH, CH, SH, NG
  - **Single-Finger Micro-Operations (10):** Tap, Double Tap, Roll (CW, CCW), Directional Swipes (Up, Down, Left, Right), Poke, Knock
- **Standardized Dual-Modality Representations:**
  - **Range-Angle-Time (RAT) Cube (`ram`):** `float32`, shape `(25, 25, 128)` — `(Time, Range, Angle)`
  - **Angle-Time Map (ATM) (`atm`):** `float32`, shape `(128, 25)` — `(Angle, Time)`

---

## Public 5-Subject Sample Dataset (`sample-v1.0.0`)

To enable immediate verification during peer review, we publicly release the preprocessed RAT + ATM dataset for **5 anonymized subjects (`S01`–`S05`)** under [Releases (`sample-v1.0.0`)](https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0). Every subject covers all **60/60 gesture classes**, with **2,888 unique samples** in total (zero duplicate hashes, zero `NaN`/`Inf` values, and zero local paths).

| File | Size (MB) | Samples | Classes | SHA-256 |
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

- **Available Now:** Data acquisition & preprocessing documentation PDF, real-world gesture demonstration video, 5-subject preprocessed sample dataset (`sample-v1.0.0`, 2,888 samples across all 60 classes), verification script, and reproduced baseline network architectures.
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
