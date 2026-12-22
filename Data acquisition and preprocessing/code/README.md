# MATLAB Signal Processing & Preprocessing Reference Code

This folder provides the core MATLAB signal processing, 2D CA-CFAR segmentation, invalid-segment filtering, and spatial/temporal alignment routines used to construct the **mmFingesture** dataset.

## File-to-Pipeline Mapping

| Script | Pipeline Stage | Key Parameters / Behavior |
| :--- | :--- | :--- |
| [`ConfigureParameter_128.m`](ConfigureParameter_128.m) | Radar Hardware Setup | TI IWR-1443 (77 GHz, 3T4R TDM-MIMO), `ADCNum=256`, `ChirpNum=128`, `Slope=64.985 MHz/µs`, `prf=80 ms` (12.5 Hz) |
| [`readDCA1000.m`](readDCA1000.m) | Binary Parsing & Integrity Check | Validates exact per-frame byte count (`256×128×3×4×2` `int16`), discards incomplete trailing frames, demultiplexes 3 TX channels |
| [`fft_1D.m`](fft_1D.m) | Range-FFT | Fast-time DC mean subtraction + Taylor window (`nbar=5`, `-70 dB`) + 256-point FFT |
| [`fft_2D.m`](fft_2D.m) | Clutter Suppression & Doppler-FFT | Vector Mean Cancellation (VMC) + first-order MTI (`[0.85, -0.85]`) + Kaiser window (`beta=8`) + centered 128-point FFT |
| [`incoherent_accumulation.m`](incoherent_accumulation.m) | Antenna Integration | Non-coherent summation across all 12 virtual channels (`sum(abs(RDM), 3) / sqrt(12)`) |
| [`CFAR_2D.m`](CFAR_2D.m) | Noise Suppression | 2D CA-CFAR (`Tr=8, Td=4, Gr=4, Gd=2, P_fa=1e-6`) on integrated RDM for micro-Doppler extraction |
| [`gen_steering_vec.m`](gen_steering_vec.m) & [`aoa_capon.m`](aoa_capon.m) | Capon (MVDR) AoA Estimation | 8-element virtual ULA, azimuth `−60°` to `+60°` at `1°` step (121 bins), diagonal loading `1e-6·I`, forward-backward averaging |
| [`detectMicroDopplerIntervals.m`](detectMicroDopplerIntervals.m) | Automated Data Segmentation | Zero-Doppler quiescent-interval detection (4–10 frames), optional asymmetric boundary refinement, Stage-1 midpoint gap recovery (`>35` frames, `±7` window), Stage-2 relaxed scan (`≤9` boundaries, min spacing 15 frames) |
| [`preprocess_single_session.m`](preprocess_single_session.m) | End-to-End Session Driver | Runs all stages on a 10-repetition `.bin` recording, exports `microDoppler_with_centers.png` for visual QC, filters invalid clips (`≤15` or `≥40` frames), and aligns valid clips to RAT `(25, 25, 128)` and ATM `(128, 25)` |

## Quick Usage (MATLAB)

```matlab
% Add this code folder to the MATLAB path and run on a single 10-repetition recording:
addpath('Data acquisition and preprocessing/code');
segments = preprocess_single_session('path/to/01_Raw_0.bin', 'output_session');
```

> **Note on Axis Order:** In the paper, the RAT cube is denoted mathematically as `25 × 128 × 25` (`Range × Angle × Time`). In both `preprocess_single_session.m` and the Python `.pkl.gz` sample release, `"ram"` is stored as `float32` with shape `(25, 25, 128)` (`Time, Range, Angle`), and `"atm"` is stored as `float32` with shape `(128, 25)` (`Angle, Time`).
