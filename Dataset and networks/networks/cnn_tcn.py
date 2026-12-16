import torch
import torch.nn as nn
from torchvision import models


class TemporalBlock(nn.Module):
    def __init__(self, in_channels, out_channels, kernel_size, dilation, dropout=0.2):
        super().__init__()
        self.pad = (kernel_size - 1) * dilation
        self.conv1 = nn.Conv1d(
            in_channels, out_channels, kernel_size, padding=self.pad, dilation=dilation
        )
        self.bn1 = nn.BatchNorm1d(out_channels)
        self.conv2 = nn.Conv1d(
            out_channels, out_channels, kernel_size, padding=self.pad, dilation=dilation
        )
        self.bn2 = nn.BatchNorm1d(out_channels)
        self.relu = nn.ReLU(inplace=True)
        self.drop = nn.Dropout(dropout)
        self.downsample = (
            nn.Conv1d(in_channels, out_channels, kernel_size=1)
            if in_channels != out_channels
            else None
        )

    def forward(self, x):
        out = self.conv1(x)
        if self.pad > 0:
            out = out[:, :, :-self.pad]
        out = self.drop(self.relu(self.bn1(out)))

        out = self.conv2(out)
        if self.pad > 0:
            out = out[:, :, :-self.pad]
        out = self.drop(self.relu(self.bn2(out)))

        res = x if self.downsample is None else self.downsample(x)
        return self.relu(out + res)


class CNNTCN(nn.Module):
    def __init__(
        self,
        num_classes=60,
        in_channels=1,
        latent_dim=512,
        tcn_channels=(256, 256, 256, 256),
        kernel_size=3,
        dropout=0.2,
    ):
        super().__init__()
        net = models.resnet18(weights=None)
        conv1 = net.conv1
        net.conv1 = nn.Conv2d(
            in_channels,
            conv1.out_channels,
            kernel_size=conv1.kernel_size,
            stride=conv1.stride,
            padding=conv1.padding,
            bias=conv1.bias is not None,
        )
        net.fc = nn.Linear(net.fc.in_features, latent_dim)
        self.encoder = net

        blocks = []
        in_ch = latent_dim
        for i, out_ch in enumerate(tcn_channels):
            blocks.append(
                TemporalBlock(in_ch, out_ch, kernel_size, dilation=2 ** i, dropout=dropout)
            )
            in_ch = out_ch
        self.tcn = nn.Sequential(*blocks)
        self.classifier = nn.Linear(tcn_channels[-1], num_classes)

    def forward(self, x):
        b, t, c, h, w = x.shape
        feat = self.encoder(x.reshape(b * t, c, h, w))
        seq = feat.reshape(b, t, -1).permute(0, 2, 1)
        out = self.tcn(seq)
        return self.classifier(out[:, :, -1])
