# Sample Distribution of the mmFingesture Dataset

This document details the exact sample distribution of the **mmFingesture** dataset across participants, gesture categories, and evaluation partitions.

---

## 1. Sample Distribution Across Participants

The dataset was collected from **35 volunteers** in total, comprising **28 males (80%)** and **7 females (20%)** (a male-to-female ratio of 4:1). During acquisition, each participant completed **3 rounds** for each of the **60 gesture categories**, performing **10 consecutive repetitions** per round with brief static pauses between repetitions. The total raw acquisition scale is **63,000 samples** (`3 rounds × 10 repetitions/round × 60 gesture categories × 35 participants`, i.e., 1,800 raw samples per participant or 1,050 raw samples per category). After three-stage invalid data removal (discarding approximately 3,000 corrupted or abnormal samples), **60,000 valid samples** are retained in total, with each participant contributing an average of approximately **1,714 valid samples**.

| Metric | Value | Metric | Value |
| :--- | :---: | :--- | :---: |
| **Participants** | 35 | **Male** | 28 (80%) |
| **Female** | 7 (20%) | **Rounds per Category** | 3 |
| **Repetitions / Round** | 10 | **Gesture Categories** | 60 |
| **Total Raw Acquisitions** | 3 × 10 × 60 × 35 = 63,000 | **Retained Valid Samples** | 60,000 (~1,714 / participant) |

---

## 2. Sample Distribution Across Gesture Categories

The **mmFingesture** dataset encompasses **60 distinct gesture categories** organized into three series (Table below). Because invalid clips are discarded based on per-clip signal quality, valid sample counts vary slightly across individual categories while remaining approximately balanced (about **1,000 valid samples per category** on average):

- **Numeric & Symbolic Gestures (20 categories):** 21,000 raw samples (`20 × 1,050`), yielding approximately **20,000 valid samples** (≈33.3% of the dataset)
- **Chinese Sign Language (CSL) Alphabet (30 categories):** 31,500 raw samples (`30 × 1,050`), yielding approximately **30,000 valid samples** (≈50.0% of the dataset)
- **Single-Finger Micro-Operations (10 categories):** 10,500 raw samples (`10 × 1,050`), yielding approximately **10,000 valid samples** (≈16.7% of the dataset)
- **Total (60 categories):** 63,000 raw samples, with **60,000 valid samples** retained (**100.0%**)

### Specific Gestures of the mmFingesture Dataset

| Series | Categories | Raw Samples | Valid Samples (Approx.) | Share | Specific Gestures |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Numeric & Symbolic** | 20 | 21,000 | ~20,000 | ~33.3% | Numbers 0–9, Finger Heart, Thumbs Up, OK, Stop, Come Here, Fist Bump, Pinky Promise, Talking, Rock, Call |
| **CSL Alphabet** | 30 | 31,500 | ~30,000 | ~50.0% | Letters A–Z, Pinyin ZH, CH, SH, NG |
| **Single-Finger Micro-Operations** | 10 | 10,500 | ~10,000 | ~16.7% | Tap, Double Tap, Roll (CW, CCW), Directional Swipes (Up, Down, Left, Right), Poke, Knock |
| **Total** | **60** | **63,000** | **60,000** | **100.0%** | **60 fine-grained gesture categories (~1,000 valid samples / category avg.)** |

---

## 3. Evaluation Partitioning Protocols

- **Sample-Level Partitioning (Section II-D):** Stratified random splitting at a **7:1:2** ratio yields **42,000** training (70%), **6,000** validation (10%), and **12,000** testing samples (20%) (~700 / ~100 / ~200 samples per category on average).
- **Cross-Participant Partitioning (Section IV-D):** **5-fold cross-participant validation** partitions the 35 participants into **28 training participants** (~48,000 samples, 80%) and **7 unseen testing participants** (~12,000 samples, 20%) in each fold.

---

For a printable formatted version, see [`Sample_Distribution.pdf`](Sample_Distribution.pdf).
