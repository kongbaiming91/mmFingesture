import torch
import torch.nn as nn


class CNN3DLSTM(nn.Module):
    def __init__(
        self,
        num_classes=60,
        in_channels=1,
        cnn_dim=512,
        hidden_size=256,
        num_layers=2,
        bidirectional=True,
        clip_length=8,
        clip_stride=4,
    ):
        super().__init__()
        self.clip_length = clip_length
        self.clip_stride = clip_stride

        self.conv3d = nn.Sequential(
            nn.Conv3d(in_channels, 64, kernel_size=3, padding=1),
            nn.BatchNorm3d(64),
            nn.ReLU(inplace=True),
            nn.MaxPool3d(kernel_size=2, stride=2),
            nn.Conv3d(64, 128, kernel_size=3, padding=1),
            nn.BatchNorm3d(128),
            nn.ReLU(inplace=True),
            nn.MaxPool3d(kernel_size=2, stride=2),
            nn.Conv3d(128, 256, kernel_size=3, padding=1),
            nn.BatchNorm3d(256),
            nn.ReLU(inplace=True),
            nn.MaxPool3d(kernel_size=2, stride=2),
        )
        self.pool = nn.AdaptiveAvgPool3d((1, 1, 1))
        self.proj = nn.Linear(256, cnn_dim)

        self.lstm = nn.LSTM(
            input_size=cnn_dim,
            hidden_size=hidden_size,
            num_layers=num_layers,
            batch_first=True,
            bidirectional=bidirectional,
        )
        out_dim = hidden_size * 2 if bidirectional else hidden_size
        self.classifier = nn.Linear(out_dim, num_classes)

    def forward(self, x):
        # x: (B, T, C, H, W)
        x = x.permute(0, 2, 1, 3, 4)
        clips = x.unfold(2, self.clip_length, self.clip_stride)
        clips = clips.permute(0, 2, 1, 5, 3, 4)
        b, n_clips, c, clip_len, h, w = clips.shape

        feat = self.conv3d(clips.reshape(b * n_clips, c, clip_len, h, w))
        feat = self.pool(feat).flatten(1)
        seq = self.proj(feat).reshape(b, n_clips, -1)

        out, _ = self.lstm(seq)
        return self.classifier(out[:, -1, :])
