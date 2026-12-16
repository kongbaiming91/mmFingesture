# Baseline Networks

PyTorch implementations of reproduced baseline architectures evaluated on the mmFingesture dataset:

| File | Class | Input Modality | Input Shape `(B, ...)` |
| :--- | :--- | :--- | :--- |
| [`resnet.py`](resnet.py) | `RadarResNet` | ATM / DTM | `(B, 1, 128, 25)` |
| [`resnet_lstm.py`](resnet_lstm.py) | `ResNetLSTM` | RAT | `(B, 25, 1, 25, 128)` |
| [`cnn3d_lstm.py`](cnn3d_lstm.py) | `CNN3DLSTM` | RAT | `(B, 25, 1, 25, 128)` |
| [`cnn_tcn.py`](cnn_tcn.py) | `CNNTCN` | RAT | `(B, 25, 1, 25, 128)` |
| [`res3d_tenet.py`](res3d_tenet.py) | `Res3DTENet` | RAT | `(B, 25, 1, 25, 128)` |

> The proposed ACDA-Net implementation and full training scripts will be released in this directory upon paper acceptance.
