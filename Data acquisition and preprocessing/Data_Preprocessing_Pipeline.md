# mmFingesture: Data Acquisition, Signal Processing, and Preprocessing Pipeline

**Associated Paper:** *mmFingesture: A Large-Scale Millimeter-Wave Radar Dataset for Fine-Grained Gesture Recognition* (Submitted to *IEEE Transactions on Human-Machine Systems*)  
**Official Repository:** https://github.com/kongbaiming91/mmFingesture

---

## 1. Overview

**mmFingesture** is a large-scale 77 GHz millimeter-wave (mmWave) radar dataset designed for fine-grained gesture recognition. It contains **60,000 valid samples** across **60 fine-grained gesture categories** collected from **35 participants** (strictly balanced at **1,000 valid samples per category**).

To support immediate reproducibility and peer-review verification, this repository provides:
- This technical documentation detailing the complete acquisition, signal processing, segmentation, quality-control, and alignment pipeline;
- A gesture demonstration video (`Real-world experiments/gesture_demo.mp4`);
- A **5-subject preprocessed sample dataset** (`S01`–`S05`, covering all 60 gesture categories) hosted via GitHub Releases, together with verification scripts.

The full 35-participant dataset (60,000 samples) and complete training codebase will be publicly released in this repository upon paper acceptance.

---

## 2. Hardware Platform and Gesture Taxonomy

### 2.1 Radar Hardware and Configuration

Data collection uses a Texas Instruments (TI) **IWR-1443** 77 GHz FMCW mmWave radar evaluation board paired with a **DCA1000** real-time data capture card. The radar employs 3 transmit (TX) and 4 receive (RX) antennas operating in time-division multiplexing MIMO (TDM-MIMO) mode. Table 1 summarizes the radar configuration.

**Table 1. Radar System Parameter Configuration**

| Parameter | Value |
| :--- | :--- |
| Radar Platform | TI IWR-1443 + DCA1000 |
| Antenna Configuration | 3 TX, 4 RX (TDM-MIMO; 8-element virtual ULA for azimuth AoA) |
| Initial Frequency ($f_c$) | 77 GHz |
| Frequency Slope ($K$) | 64.985 MHz/µs |
| Total Sweep Bandwidth ($B$) | 3899.1 MHz (Effective ADC bandwidth: 3327.23 MHz) |
| Range Resolution ($\Delta R$) | 4.51 cm |
| ADC Start Time | 6.0 µs |
| ADC Samples per Chirp ($s$) | 256 |
| ADC Sampling Rate ($f_s$) | 5000 ksps |
| Chirp Loops per Frame ($N_c$) | 128 |
| Frame Period ($T_f$) | 80 ms (Frame Rate: 12.5 Hz) |

### 2.2 Gesture Categories

The 60 fine-grained gesture classes are organized into three semantic series, as summarized in Table 2.

**Table 2. Gesture Categories in mmFingesture (60 Classes Total)**

| Series | Count | Specific Gestures |
| :--- | :---: | :--- |
| **Numeric & Symbolic** | 20 | Numbers 0–9, Finger Heart, Thumbs Up, OK, Stop, Come Here, Fist Bump, Pinky Promise, Talking, Rock, Call |
| **CSL Alphabet** | 30 | Chinese Sign Language Letters A–Z, Pinyin ZH, CH, SH, NG |
| **Single-Finger Micro-Operations** | 10 | Tap, Double Tap, Roll (CW, CCW), Directional Swipes (Up, Down, Left, Right), Poke, Knock |

---

## 3. Data Acquisition Protocol

All recordings were collected in a controlled indoor laboratory environment to minimize external interference.

- **Spatial Setup:** Participants sit approximately **0.5–0.8 m** from the radar and perform gestures within a standardized **20–30 cm** near-field hand interaction zone directly in front of the radar.
- **Repeated Acquisitions:** A total of **35 participants** took part in data collection. In each continuous recording session, a participant performs **10 consecutive repetitions** of the same gesture, separated by brief static pauses to enable clean boundary detection. After multiple sessions and quality filtering, exactly **1,000 valid samples** are retained for each of the 60 gesture categories (**60,000 samples** in total).
- **Acquisition Duration:** At a frame period of **80 ms** (12.5 Hz), each individual gesture lasts approximately **2.0 s** (around **25 frames**), and each 10-repetition session lasts **20–25 s** (typically 250–310 frames). After automated segmentation, physically valid gesture clips span **16–39 frames (1.28–3.12 s)**, accommodating natural speed variations across participants.

---

## 4. Signal Processing Pipeline (RAT Cube and ATM Generation)

For each radar frame $t$, raw intermediate frequency (IF) ADC samples are organized as $\mathbf{R}_{\text{fdata}}(t) \in \mathbb{C}^{s \times N_c \times tr}$ ($256 \times 128 \times 12$). The signal processing chain converts raw data into two complementary radar representations: the **Range-Angle-Time (RAT) cube** and the **Angle-Time Map (ATM)**.

1. **Range-FFT:** DC mean subtraction and a 256-point Range-FFT with a Taylor window are applied along the fast-time ADC axis to obtain Range Data. To focus on the hand interaction zone, only the **first 25 range bins** ($0\text{–}1.13\text{ m}$ at $4.51\text{ cm}$ range resolution) are retained.
2. **Doppler-FFT & Clutter Suppression:** Vector Mean Cancellation (VMC) and a first-order Moving Target Indicator (MTI) filter ($[0.85, -0.85]$) suppress static background clutter. A 128-point Doppler-FFT with a Kaiser window is then applied along the slow-time chirp axis, followed by non-coherent antenna integration across all 12 virtual channels to form the Range-Doppler Map (RDM).
3. **Capon (MVDR) Angle-of-Arrival Estimation:** Forward-backward averaged Capon beamforming with diagonal loading ($10^{-6}\mathbf{I}$) is applied over the 8-element virtual uniform linear array (ULA) across azimuth angles from **$-60^\circ$ to $+60^\circ$** at **$1^\circ$ spacing** ($N_\theta = 121$ discrete angle bins).
4. **Feature Construction:**
   - **Range-Angle Map (RAM):** Power is summed across Doppler bins (*Doppler-bin Summation*) and compressed to logarithmic (dB) scale, forming a 2D map $\mathbf{X}_{\text{RAM}}(t) \in \mathbb{R}^{25 \times 121}$ for each frame $t$.
   - **Range-Angle-Time (RAT) Cube:** Consecutive RAMs are stacked along the time axis (*Temporal Stacking*) to preserve 3D spatial-range evolution.
   - **Angle-Time Map (ATM):** Range-Angle power values are summed across the 25 range bins and stacked across time frames (*Range-bin Summation & Temporal Stacking*) to capture high-SNR continuous angular-temporal motion trajectories.

---

## 5. Automated Segmentation, Quality Control, and Alignment

### 5.1 Micro-Doppler-Guided Data Segmentation

Rather than blind fixed-window slicing, we use a micro-Doppler-guided quiescent-interval algorithm to separate individual gestures from each continuous 10-repetition recording:

1. **Clutter Removal and Micro-Doppler Extraction:** A pre-recorded, frame-averaged empty-scene background profile is subtracted from the non-coherently integrated RDM. A **2D Cell-Averaging Constant False Alarm Rate (2D CA-CFAR)** detector (reference cells $T_r = 8, T_d = 4$; guard cells $G_r = 4, G_d = 2$; false alarm rate $P_{\text{fa}} = 10^{-6}$) is applied per frame and summed along the range axis to produce a denoised micro-Doppler sequence.
2. **Quiescent-Interval Detection:** Static pauses between consecutive gestures are detected as **4–10 consecutive frames** whose energy stays strictly within the zero-Doppler band without non-zero Doppler fluctuations. For gestures with asymmetric motion strokes, low-velocity Doppler energy on both sides is compared to refine the pause boundaries. The midpoints of all detected pauses define the initial segmentation boundaries.
3. **Two-Stage Gap-Recovery Search:** To prevent adjacent gestures from being merged when a pause is brief or weak, two recovery stages are applied:
   - **Stage 1 (Midpoint-Neighborhood Gap Filling):** Whenever two adjacent boundaries are separated by more than **35 frames (2.8 s)**, the algorithm searches a **$\pm 7$-frame** window around their midpoint for **$\ge 2$ consecutive static frames** and inserts a new boundary midpoint.
   - **Stage 2 (Relaxed-Criterion Supplementary Scanning):** If the total boundary count remains **$\le 9$** after Stage 1, the recording start and end are treated as virtual boundaries. Remaining intervals **$\ge 35$ frames** are scanned (enforcing a minimum spacing of **15 frames**, i.e., 1.2 s) using a relaxed outer zero-Doppler silence check across frames $c$, $c+1$, and $c+3$, followed by boundary sorting and deduplication.

### 5.2 Three-Stage Invalid Data Removal

A three-stage quality-control procedure removes corrupted or abnormal samples:

1. **Binary Stream Integrity Check:** Every raw `.bin` file is verified against the exact expected per-frame byte size ($256 \times 128 \times 3 \times 4 \times 2$ `int16` values). Corrupted files and incomplete frames caused by transmission packet loss are discarded.
2. **Duration-Based Sanity Filtering:** Segmented clips with duration **$\le 15$ frames** (indicating noise spikes or aborted motions) or **$\ge 40$ frames** (indicating missed boundaries or merged gestures) are automatically rejected. Only physically valid clips spanning **16–39 frames (1.28–3.12 s)** are kept.
3. **Visual Inspection and Tensor Validation:** Diagnostic micro-Doppler maps overlaid with detected boundary centerlines are automatically plotted for every recording session for visual verification, removing heavily interfered or mis-executed samples. During dataset packaging, automated integrity checks discard any sample with missing modalities or mismatched tensor shapes.

### 5.3 Spatial, Cross-Modal, and Temporal Alignment

- **Spatial Alignment:** Every frame is cropped to the fixed near-field ROI (first **25 range bins**, 0–1.13 m) and fixed azimuth FoV (**$-60^\circ$ to $+60^\circ$**, 121 bins). The angle axis is then symmetrically zero-padded from **121 to 128 bins** (`+3` left, `+4` right) to align with stride-2 convolutional downsampling.
- **Cross-Modal Alignment:** The exact same frame segmentation indices are applied synchronously to both the per-frame RAM sequence and the ATM, guaranteeing strict frame-level and angle-axis correspondence between the two modalities.
- **Temporal Alignment & Power Scaling:** After sorting frames by numeric index, variable-length clips (16–39 frames) are standardized to a uniform length of **$T = 25$ frames (2.0 s)** via **tail zero-padding** for clips shorter than 25 frames and **temporal truncation** to the first 25 frames for clips longer than 25 frames. This preserves true physical gesture cadence without temporal-stretching distortion. Radar power spectra are kept in logarithmic (dB) scale without destructive per-sample Min-Max rescaling, preserving physical signal-to-clutter contrast while internal feature statistics are normalized by Batch Normalization layers in the network.

The resulting uniform network inputs are:
- **RAT Cube:** $\mathbf{X}_{\text{RAT}} \in \mathbb{R}^{25 \times 25 \times 128}$ (Time $T=25$, Range $N_r=25$, Padded Angle $N_\theta=128$)
- **ATM:** $\mathbf{X}_{\text{ATM}} \in \mathbb{R}^{128 \times 25}$ (Padded Angle $N_\theta=128$, Time $T=25$)

### 5.4 End-to-End Real-Data Illustration

![End-to-End Preprocessing Pipeline on Real Radar Data](assets/preprocessing_pipeline_illustration.png)

**Fig. 1.** End-to-end illustration of the gesture preprocessing pipeline on a real 10-repetition recording (CSL gesture "W", 250 frames = 20.0 s). **(a)** 2D CA-CFAR micro-Doppler sequence showing detected zero-Doppler quiescent intervals (green bands), segmentation centerlines (white dashed lines), Stage-1 gap recovery triggered at frame 19.5 (yellow dash-dot line), rejected abnormal clips ($\le 15$ frames, red hatched areas), and 10 retained valid gesture clips `G1`–`G10` (16–27 frames). **(b)** Continuous Capon Angle-Time Map ($-60^\circ$ to $+60^\circ$, 121 bins, first 25 range bins) sliced with the exact same boundaries. **(c)** Aligned RAT cube ($25 \times 128 \times 25$) for clip `G2`, showing the 25-bin range ROI, symmetric angle zero-padding (121 to 128 bins), and tail zero-padding to $T = 25$ frames. **(d)** Aligned ATMs ($128 \times 25$), contrasting tail zero-padding for short clip `G2` (21 to 25 frames) and temporal truncation for long clip `G8` (27 to 25 frames).

---

## 6. Sample Dataset Format (5-Subject Public Release: `sample-v1.0.0`)

The 5-subject preprocessed preview dataset (`S01`–`S05`, **2,888 unique samples** covering all **60/60 gesture classes** per subject) is publicly hosted under **GitHub Releases**:

- **Release URL:** https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0

**Table 3. Public 5-Subject Sample Release Summary (`sample-v1.0.0`)**

| File | Size (MB) | Samples | Classes | SHA-256 |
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

### Quick Verification Snippet

```python
import gzip, pickle

with gzip.open("mmFingesture_S01.pkl.gz", "rb") as f:
    samples = pickle.load(f)

print(f"Loaded {len(samples)} samples from S01")
s0 = samples[0]
print("Class:", s0["label"], s0["class_name"])
print("RAT shape:", s0["features"]["ram"].shape)  # (25, 25, 128)
print("ATM shape:", s0["features"]["atm"].shape)  # (128, 25)
```

For full integrity verification across all five downloaded files, run:

```bash
python "Dataset and networks/dataset/verify_sample_dataset.py" --data-dir /path/to/downloaded_release
```
