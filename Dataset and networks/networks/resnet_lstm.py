import torch
import torch.nn as nn
from torchvision import models


class ResNetLSTM(nn.Module):
    def __init__(
        self,
        num_classes=60,
        in_channels=1,
        latent_dim=512,
        hidden_size=256,
        num_layers=2,
        bidirectional=True,
    ):
        super().__init__()
        net = models.resnet34(weights=None)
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

        self.lstm = nn.LSTM(
            input_size=latent_dim,
            hidden_size=hidden_size,
            num_layers=num_layers,
            batch_first=True,
            bidirectional=bidirectional,
        )
        out_dim = hidden_size * 2 if bidirectional else hidden_size
        self.classifier = nn.Linear(out_dim, num_classes)

    def forward(self, x):
        b, t, c, h, w = x.shape
        feat = self.encoder(x.reshape(b * t, c, h, w))
        seq = feat.reshape(b, t, -1)
        out, _ = self.lstm(seq)
        return self.classifier(out[:, -1, :])
