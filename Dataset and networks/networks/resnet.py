import torch
import torch.nn as nn
from torchvision import models


class RadarResNet(nn.Module):
    def __init__(self, num_classes=60, in_channels=1, backbone="resnet18", feature_dim=512):
        super().__init__()
        if backbone == "resnet18":
            net = models.resnet18(weights=None)
        elif backbone == "resnet34":
            net = models.resnet34(weights=None)
        else:
            raise ValueError(f"Unsupported backbone: {backbone}")

        conv1 = net.conv1
        net.conv1 = nn.Conv2d(
            in_channels,
            conv1.out_channels,
            kernel_size=conv1.kernel_size,
            stride=conv1.stride,
            padding=conv1.padding,
            bias=conv1.bias is not None,
        )
        in_features = net.fc.in_features
        net.fc = nn.Linear(in_features, feature_dim)
        self.backbone = net
        self.classifier = nn.Linear(feature_dim, num_classes)

    def forward(self, x):
        feat = self.backbone(x)
        return self.classifier(feat)
