# mmFingesture: Data Acquisition, Signal Processing, and Preprocessing Pipeline

**Associated Paper:** *mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition* (Submitted to *IEEE Transactions on Human-Machine Systems*)  
**Official Repository:** https://github.com/kongbaiming91/mmFingesture  
**Reference MATLAB Code:** [`code/`](code/) (see [`code/README.md`](code/README.md))

---

## 1. Overview & Quick 5-Point Acquisition/Preprocessing Summary

**mmFingesture** is a large-scale 77 GHz millimeter-wave (mmWave) radar dataset for fine-grained gesture recognition. Starting from **63,000 raw acquisitions** (`3 rounds × 10 repetitions/round × 60 gesture categories × 35 participants`), three-stage invalid data removal retains **60,000 valid samples** across **60 fine-grained gesture categories** from **35 participants** (28 males, 7 females; 4:1 male-to-female ratio), averaging approximately **1,000 valid samples per category** and **1,714 valid samples per participant**.

For direct verification of data acquisition and preprocessing procedures, Table 0 maps the five core protocol components to their exact specifications, sections, and reference scripts in this repository.

**Table 0. Quick Reference to Acquisition & Preprocessing Details**

| Protocol Aspect | Exact Specification in mmFingesture | Section | Reference Code |
| :--- | :--- | :---: | :--- |
| **Number of Repeated Acquisitions** | **3 rounds × 10 repetitions/round × 60 categories × 35 participants = 63,000 raw samples** (1,050/category, brief static pauses between repetitions); after three-stage invalid data removal, **60,000 valid samples** are retained in total (~1,000/category and ~1,714/participant on average) | [Section 3.1](#31-number-of-repeated-acquisitions) | [`preprocess_single_session.m`](code/preprocess_single_session.m) |
| **Acquisition Duration** | Frame period **80 ms (12.5 Hz)**; **~2.0 s (~25 frames)** per single gesture; **20–25 s (250–310 frames)** per 10-repetition session; valid segmented clips span **16–39 frames (1.28–3.12 s)** | [Section 3.2](#32-acquisition-duration) | [`ConfigureParameter_128.m`](code/ConfigureParameter_128.m) |
| **Data Segmentation** | Micro-Doppler-guided **zero-Doppler quiescent-interval detection** on 2D CA-CFAR micro-Doppler maps (`Tr=8, Td=4, Gr=4, Gd=2, P_fa=1e-6`), with **two-stage gap recovery** (midpoint search for gaps > 35 frames + relaxed scan when ≤ 9 boundaries) | [Section 5.1](#51-data-segmentation-micro-doppler-guided-quiescent-interval-algorithm) | [`CFAR_2D.m`](code/CFAR_2D.m), [`detectMicroDopplerIntervals.m`](code/detectMicroDopplerIntervals.m) |
| **Invalid Data Removal** | **Three-stage QC:** (1) binary frame-size integrity check (`256×128×3×4×2` `int16`/frame), (2) automatic duration filtering (rejects ≤ 15 or ≥ 40 frames), (3) diagnostic visual inspection (`microDoppler_with_centers.png`) + tensor validation | [Section 5.2](#52-invalid-data-removal-three-stage-quality-control) | [`readDCA1000.m`](code/readDCA1000.m), [`preprocess_single_session.m`](code/preprocess_single_session.m) |
| **Data Alignment** | Spatial ROI (**25 range bins**, 0–1.13 m; **−60° to +60°**, 121 bins symmetrically zero-padded `+3/+4` to **128**); synchronous cross-modal RAM/ATM slicing; temporal standardization to **T = 25 frames** (tail zero-padding < 25 / first-25 truncation > 25); dB scale preserved | [Section 5.3](#53-data-alignment-spatial-cross-modal-and-temporal-standardization) | [`preprocess_single_session.m`](code/preprocess_single_session.m) |

To support immediate peer-review verification, this repository provides:
- This technical document (Markdown + PDF) and core MATLAB preprocessing scripts ([`code/`](code/));
- Real-world demonstration recordings ([`Real-world experiments/`](../Real-world%20experiments/): [`fine_grained_current_work_demo.mp4`](../Real-world%20experiments/fine_grained_current_work_demo.mp4) for Current Work and [`few_shot_next_step_demo.mp4`](../Real-world%20experiments/few_shot_next_step_demo.mp4) for Next-Step Work);
- A **5-subject preprocessed sample dataset** (`S01`–`S05`, **2,888 unique samples**, all **60/60 categories** per subject) under GitHub Releases (`sample-v1.0.0`), with automated verification scripts ([`verify_sample_dataset.py`](../Dataset%20and%20networks/dataset/verify_sample_dataset.py)).

The complete 35-participant dataset (60,000 samples) and full training codebase will be publicly released upon paper acceptance.

---

## 2. Hardware Platform, Participants, and Gesture Taxonomy

### 2.1 Radar Hardware and Configuration

Data collection uses a Texas Instruments (TI) **IWR-1443** 77 GHz FMCW mmWave radar evaluation board paired with a **DCA1000** real-time data capture card. The radar operates in 3 transmit (TX) × 4 receive (RX) time-division multiplexing MIMO (TDM-MIMO) mode. Table 1 summarizes the exact parameters configured in [`ConfigureParameter_128.m`](code/ConfigureParameter_128.m).

**Table 1. Radar System Parameter Configuration**

| Parameter | Value |
| :--- | :--- |
| Radar Platform | TI IWR-1443 + DCA1000 |
| Antenna Configuration | 3 TX, 4 RX (TDM-MIMO; 12 virtual channels, 8-element azimuth virtual ULA) |
| Start Frequency (f_start) | 77 GHz |
| Frequency Slope (K) | 64.985 MHz/µs |
| Total Sweep Bandwidth (B_total) | 3899.10 MHz (Effective ADC bandwidth: 3327.23 MHz) |
| Range Resolution (ΔR) | 4.51 cm |
| ADC Start Time | 6.0 µs |
| ADC Samples per Chirp (s) | 256 |
| ADC Sampling Rate (f_s) | 5000 ksps |
| Chirp Loops per Frame (N_c) | 128 |
| Frame Period (T_f) | 80 ms (Frame Rate: 12.5 Hz) |

### 2.2 Participant Demographics and Category Distribution

- **Participants:** **35 healthy adult volunteers** (28 males and 7 females, a **4:1 male-to-female ratio**), introducing natural inter-subject variations in hand size, finger kinematics, and execution speed.
- **Raw Collection & Retained Valid Count:** Across the 35 participants, **3 rounds × 10 repetitions/round × 60 gesture categories × 35 participants = 63,000 raw samples** (1,050 raw samples/category; 1,800 raw samples/participant) are initially recorded. After three-stage invalid data removal (discarding approximately 3,000 corrupted or abnormal clips), **60,000 valid samples** are retained in total. Because invalid clips are removed based on per-clip signal quality, valid sample counts vary slightly across individual categories while remaining approximately balanced (**~1,000 valid samples per category** and **~1,714 valid samples per participant** on average).

### 2.3 Gesture Categories

The 60 fine-grained gesture categories are organized into three semantic series (Table 2).

**Table 2. Gesture Categories in mmFingesture (60 Categories Total)**

| Series | Count | Specific Gestures |
| :--- | :---: | :--- |
| **Numeric & Symbolic** | 20 | Numbers 0–9, Finger Heart, Thumbs Up, OK, Stop, Come Here, Fist Bump, Pinky Promise, Talking, Rock, Call |
| **CSL Alphabet** | 30 | Chinese Sign Language Letters A–Z, Pinyin ZH, CH, SH, NG |
| **Single-Finger Micro-Operations** | 10 | Tap, Double Tap, Roll (CW, CCW), Directional Swipes (Up, Down, Left, Right), Poke, Knock |

---

## 3. Data Acquisition Protocol

All recordings were collected in a controlled indoor laboratory environment to minimize external multi-person interference.

### 3.1 Number of Repeated Acquisitions

- For each of the 60 gesture categories, every participant completes **3 acquisition rounds**, performing **10 consecutive repetitions per round** separated by brief static hand pauses to produce clear inter-gesture boundaries.
- In total, **3 rounds × 10 repetitions/round × 60 gesture categories × 35 participants = 63,000 raw samples** (1,050 raw samples per category, or 1,800 raw samples per participant) are initially collected.
- After automated segmentation and three-stage invalid data removal (Section 5.2), **60,000 valid samples** are retained in total across the 60 gesture categories (approximately **1,000 valid samples per category** and **1,714 valid samples per participant** on average).

### 3.2 Acquisition Duration

- At the configured **80 ms frame period (12.5 Hz)**, each individual gesture lasts approximately **2.0 s (~25 frames)**.
- Each 10-repetition continuous recording session spans approximately **20–25 s (250–310 frames)**.
- After automated segmentation, physically valid gesture clips span **16–39 frames (1.28–3.12 s)**, accommodating natural inter-subject execution-speed variations before standardization to uniform length T = 25 frames.

### 3.3 Spatial Setup

- Participants sit approximately **0.5–0.8 m** in front of the radar.
- Gestures are performed within a standardized **20–30 cm** near-field hand interaction zone directly facing the radar antenna array.

---

## 4. Signal Processing Pipeline (RAT Cube and ATM Generation)

For each radar frame t, raw intermediate frequency (IF) ADC samples parsed by [`readDCA1000.m`](code/readDCA1000.m) form a complex cube of shape `256 × 128 × 12` (`ADC samples × chirp loops × virtual channels`). The signal processing chain transforms raw radar frames into two complementary representations: the **Range-Angle-Time (RAT) cube** and the **Angle-Time Map (ATM)**.

1. **Range-FFT ([`fft_1D.m`](code/fft_1D.m)):** Fast-time DC mean subtraction (averaged across chirps and antennas) and a 256-point Range-FFT with a Taylor window (`nbar = 5`, `-70 dB` sidelobe attenuation) are applied along the ADC sample axis. To isolate the near-field hand interaction zone, only the **first 25 range bins (0–1.13 m at 4.51 cm resolution)** are retained.
2. **Doppler-FFT & Clutter Suppression ([`fft_2D.m`](code/fft_2D.m), [`incoherent_accumulation.m`](code/incoherent_accumulation.m)):** A 128-point centered Doppler-FFT with a Kaiser window (`beta = 8`) is applied along the slow-time chirp axis, followed by non-coherent antenna integration (`sum(|RDM|, 3) / sqrt(12)`) across all 12 virtual channels to form the Range-Doppler Map (RDM). A pre-recorded, frame-averaged empty-scene background profile (`backgroundMean_128`) is then subtracted to remove static background clutter.
3. **Capon (MVDR) Angle-of-Arrival Estimation ([`gen_steering_vec.m`](code/gen_steering_vec.m), [`aoa_capon.m`](code/aoa_capon.m)):** For each of the first 25 range bins, forward-backward spatially smoothed Capon beamforming with diagonal loading (`1e-6 · I`) is applied over the **8-element virtual azimuth ULA** across **−60° to +60°** at **1° resolution** (`N_θ = 121` azimuth bins).
4. **Dual-Modality Feature Construction ([`preprocess_single_session.m`](code/preprocess_single_session.m)):**
   - **Range-Angle Map (RAM):** Per-frame Capon power spectrum across the 25 range bins and 121 azimuth bins, compressed to logarithmic (dB) scale (`10 · log10(P + eps)`), yielding a `25 × 121` map per frame.
   - **Range-Angle-Time (RAT) Cube:** Consecutive per-frame RAMs stacked along the time axis to preserve fine-grained 3D range-angle finger structure.
   - **Angle-Time Map (ATM):** Range-summed angular energy across the 25 range bins stacked over time frames (in dB scale) to capture high-SNR, continuous angular-temporal motion trajectories.

---

## 5. Data Segmentation, Invalid Data Removal, and Data Alignment

### 5.1 Data Segmentation (Micro-Doppler-Guided Quiescent-Interval Algorithm)

Instead of blind fixed-window slicing, individual gestures are separated from each continuous 10-repetition recording using a micro-Doppler-guided quiescent-interval algorithm ([`CFAR_2D.m`](code/CFAR_2D.m) and [`detectMicroDopplerIntervals.m`](code/detectMicroDopplerIntervals.m)):

1. **Clutter Removal and Micro-Doppler Extraction:** First, a pre-recorded empty-scene background profile is subtracted from the non-coherently integrated RDM to remove static clutter. Next, a **2D Cell-Averaging Constant False Alarm Rate (2D CA-CFAR)** detector (reference cells `Tr = 8, Td = 4`; guard cells `Gr = 4, Gd = 2`; false alarm rate `P_fa = 1e-6`) is applied per frame and summed along the range dimension to construct a denoised `[128 × numFrames]` micro-Doppler sequence.
2. **Primary Quiescent-Interval Detection:** Static inter-gesture pauses are detected as **4–10 consecutive frames** (`initialConsecutive = 4`, `extensionWindow = 3`, `maxIntervalLength = 10`, `skipAfterEnd = 12`) whose non-zero CFAR detections remain confined to the central zero-Doppler band (Doppler bins 63–67) while guard bins (62 and 68) are silent. Interval extension terminates immediately if non-zero motion energy appears in outer Doppler bins (1–60 or 70–128). For gestures with asymmetric motion strokes (`applyAdjustment = true`), low-velocity Doppler energy on both sides of zero-Doppler (bins 55–62 vs. 68–75) over the preceding 8 frames is compared to refine the pause boundary. The midpoints of all detected pauses define the initial segmentation centerlines.
3. **Two-Stage Gap-Recovery Search:** To prevent adjacent gestures from being merged when a pause is brief or weak, two recovery stages run automatically:
   - **Stage 1 (Midpoint-Neighborhood Gap Filling):** Whenever two adjacent boundaries are separated by **> 35 frames (> 2.80 s)**, the algorithm searches a **±7-frame** window around their midpoint for **≥ 2 consecutive quiet frames** and inserts a new boundary midpoint.
   - **Stage 2 (Relaxed-Criterion Supplementary Scanning):** If the total boundary count remains **≤ 9** after Stage 1, the recording start and end act as virtual boundaries. Remaining intervals **≥ 35 frames** are scanned (enforcing a minimum inter-boundary spacing of **15 frames**, i.e., 1.20 s) using a relaxed outer silence check at Doppler bins `[60, 70]` across frames `c`, `c+1`, and `c+3`, followed by boundary sorting and deduplication.

### 5.2 Invalid Data Removal (Three-Stage Quality Control)

Corrupted, incomplete, or mis-executed samples are removed through three sequential stages:

1. **Stage 1 — Binary Stream Integrity Check ([`readDCA1000.m`](code/readDCA1000.m)):** Each raw `.bin` file is verified against the exact per-frame `int16` count (`256 × 128 × 3 × 4 × 2 = 786,432` values/frame). Incomplete trailing frames caused by transmission packet loss are truncated, and empty or corrupted files are discarded.
2. **Stage 2 — Duration-Based Sanity Filtering ([`preprocess_single_session.m`](code/preprocess_single_session.m)):** Segmented intervals with duration **≤ 15 frames (≤ 1.20 s)** (noise spikes or aborted motions) or **≥ 40 frames (≥ 3.20 s)** (missed pauses or merged repetitions) are automatically rejected. Only physically valid clips spanning **16–39 frames (1.28–3.12 s)** are kept.
3. **Stage 3 — Visual Inspection and Automated Tensor Validation:** A diagnostic micro-Doppler overview plot overlaid with detected boundary centerlines (`microDoppler_with_centers.png`) is exported for every recording session to visually discard heavily interfered or mis-executed gestures. During dataset packaging, automated checks (reproducible via [`verify_sample_dataset.py`](../Dataset%20and%20networks/dataset/verify_sample_dataset.py)) verify zero missing modalities, zero `NaN`/`Inf` values, zero duplicate hashes, and exact tensor shapes. Across the 63,000 raw acquisitions, this three-stage quality control retains **60,000 valid samples** in total.

### 5.3 Data Alignment (Spatial, Cross-Modal, and Temporal Standardization)

- **Spatial Alignment:** Every frame is cropped to the fixed near-field ROI (first **25 range bins**, 0–1.13 m) and fixed azimuth FoV (**−60° to +60°**, 121 bins). The azimuth axis is symmetrically zero-padded from **121 to 128 bins** (`+3` left, `+4` right) to ensure clean divisibility under stride-2 convolutional downsampling.
- **Cross-Modal Alignment:** Identical frame start/end indices `[sFrame, eFrame]` slice both the per-frame RAM sequence and the continuous ATM synchronously, guaranteeing strict frame-level and angle-axis alignment between RAT and ATM.
- **Temporal Alignment & Power Scaling:** Variable-length valid clips (16–39 frames) are standardized to a uniform length of **T = 25 frames (2.0 s)** via **tail zero-padding** for clips shorter than 25 frames and **first-25-frame truncation** for clips longer than 25 frames. This preserves true physical gesture cadence without temporal-stretching distortion. Logarithmic (dB) radar power scale (`10 · log10(P + ε)`) is retained without destructive per-sample Min-Max rescaling so physical signal-to-clutter contrast is preserved, while internal feature distributions are normalized by Batch Normalization layers during training.

**Table 3. Paper Mathematical Notation vs. Stored Tensor Layout**

| Representation | Dictionary Key | Paper Mathematical Notation | Stored Tensor Shape (`float32`) | Axis Ordering in File |
| :--- | :---: | :--- | :---: | :--- |
| **RAT Cube** | `"ram"` | 25 × 128 × 25 (Range × Angle × Time) | `(25, 25, 128)` | `(Time, Range, Angle)` |
| **ATM** | `"atm"` | 128 × 25 (Angle × Time) | `(128, 25)` | `(Angle, Time)` |

### 5.4 End-to-End Real-Data Illustration

![End-to-End Preprocessing Pipeline on Real Radar Data](assets/preprocessing_pipeline_illustration.png)

**Fig. 1.** End-to-end illustration of the gesture preprocessing pipeline on a real 10-repetition recording (CSL gesture "W", 250 frames = 20.0 s). **(a)** 2D CA-CFAR micro-Doppler sequence showing detected zero-Doppler quiescent intervals (green bands), segmentation centerlines (white dashed lines), Stage-1 gap recovery triggered at frame 19.5 (yellow dash-dot line), rejected abnormal clips (≤ 15 frames, red hatched areas), and 10 retained valid gesture clips `G1`–`G10` (16–27 frames). **(b)** Continuous Capon Angle-Time Map (−60° to +60°, 121 bins, first 25 range bins) sliced with the exact same boundaries. **(c)** Aligned RAT cube (25 × 128 × 25 in paper notation; stored as `(25, 25, 128)` Time × Range × Angle) for clip `G2`, showing the 25-bin range ROI, symmetric angle zero-padding (121 to 128 bins), and tail zero-padding to T = 25 frames. **(d)** Aligned ATMs (`128 × 25`), contrasting tail zero-padding for short clip `G2` (21 to 25 frames) and temporal truncation for long clip `G8` (27 to 25 frames).

---

## 6. Sample Dataset Format (5-Subject Public Release: `sample-v1.0.0`)

The 5-subject preprocessed preview dataset (`S01`–`S05`, **2,888 unique samples** covering all **60/60 gesture categories** per subject) is publicly hosted under **GitHub Releases**:

- **Release URL:** https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0

**Table 4. Public 5-Subject Sample Release Summary (`sample-v1.0.0`)**

| File | Size (MB) | Samples | Categories | SHA-256 |
| :--- | :---: | :---: | :---: | :--- |
| `mmFingesture_S01.pkl.gz` | 88.59 | 591 | 60/60 | `4957e56419a72d856b4e0f81c32380965338063d6e38415d62abb78e942ea155` |
| `mmFingesture_S02.pkl.gz` | 85.93 | 567 | 60/60 | `c0c81f5dc1c10f1b980fd19332e7eec7f171b08d961d24223ef63766f8126288` |
| `mmFingesture_S03.pkl.gz` | 86.48 | 583 | 60/60 | `21de5eeb224996098b7688d2cea8f8627806744ab99a4f5686004c10b4d7f14c` |
| `mmFingesture_S04.pkl.gz` | 85.74 | 574 | 60/60 | `165507d4221934cb2b0d9d3c9a15eeda07ac67378387b952f690fc19c25470d3` |
| `mmFingesture_S05.pkl.gz` | 86.33 | 573 | 60/60 | `c138edb6d82728ea14bdfd545215774b54234618b8a43b1bdb84683d908729eb` |
| **Total** | **433.07** | **2,888** | **60/60** | Zero duplicates, zero NaN/Inf, zero local paths |

Each `.pkl.gz` file unpickles to a Python `list` of sample dictionaries with the following schema:

```python
{
    "features": {
        "ram": np.ndarray,   # float32, shape (25, 25, 128) -> (Time, Range, Angle)
        "atm": np.ndarray,   # float32, shape (128, 25)     -> (Angle, Time)
    },
    "label": int,            # integer class ID in [0, 59]
    "class_name": str,       # gesture name matching Table 2 / classes.json
    "subject_id": str,       # anonymized subject ID ("S01" .. "S05")
    "sample_id": str,        # unique anonymized sample identifier
}
```

### Quick Verification

```bash
python "Dataset and networks/dataset/verify_sample_dataset.py" --data-dir /path/to/downloaded_release
```
