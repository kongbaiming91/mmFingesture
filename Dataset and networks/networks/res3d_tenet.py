import math
import torch
import torch.nn as nn


class PositionalEncoding(nn.Module):
    def __init__(self, d_model, dropout=0.1, max_len=128):
        super().__init__()
        self.dropout = nn.Dropout(p=dropout)
        position = torch.arange(max_len).unsqueeze(1)
        div_term = torch.exp(torch.arange(0, d_model, 2) * (-math.log(10000.0) / d_model))
        pe = torch.zeros(max_len, d_model)
        pe[:, 0::2] = torch.sin(position * div_term)
        pe[:, 1::2] = torch.cos(position * div_term)
        self.register_buffer("pe", pe)

    def forward(self, x):
        x = x + self.pe[: x.size(1)].unsqueeze(0)
        return self.dropout(x)


class ResBlock3D(nn.Module):
    def __init__(self, in_channels, out_channels):
        super().__init__()
        self.conv1 = nn.Conv3d(in_channels, out_channels, kernel_size=3, padding=1)
        self.bn1 = nn.BatchNorm3d(out_channels)
        self.conv2 = nn.Conv3d(out_channels, out_channels, kernel_size=3, padding=1)
        self.bn2 = nn.BatchNorm3d(out_channels)
        self.conv3 = nn.Conv3d(out_channels, out_channels, kernel_size=3, padding=1)
        self.bn3 = nn.BatchNorm3d(out_channels)
        self.relu = nn.ReLU(inplace=True)
        self.skip = (
            nn.Conv3d(in_channels, out_channels, kernel_size=1)
            if in_channels != out_channels
            else nn.Identity()
        )

    def forward(self, x):
        out = self.relu(self.bn1(self.conv1(x)))
        out = self.relu(self.bn2(self.conv2(out)))
        out = self.bn3(self.conv3(out))
        return self.relu(out + self.skip(x))


class Res3DTENet(nn.Module):
    def __init__(
        self,
        num_classes=60,
        input_shape=(25, 1, 25, 128),
        embed_dim=256,
        nhead=4,
        num_layers=3,
    ):
        super().__init__()
        t_dim, c_dim, h_dim, w_dim = input_shape
        self.t_dim = t_dim

        self.block1 = ResBlock3D(c_dim, 16)
        self.pool1 = nn.MaxPool3d(kernel_size=(1, 2, 2))
        self.block2 = ResBlock3D(16, 32)

        with torch.no_grad():
            dummy = torch.zeros(1, c_dim, t_dim, h_dim, w_dim)
            out = self.block2(self.pool1(self.block1(dummy)))
            flat_dim = out.shape[1] * out.shape[3] * out.shape[4]

        self.proj = nn.Linear(flat_dim, embed_dim)
        self.pos_enc = PositionalEncoding(embed_dim, max_len=max(64, t_dim + 1))
        enc_layer = nn.TransformerEncoderLayer(
            d_model=embed_dim, nhead=nhead, batch_first=True, norm_first=True
        )
        self.encoder = nn.TransformerEncoder(enc_layer, num_layers=num_layers)
        self.norm = nn.LayerNorm(embed_dim)
        self.head = nn.Sequential(
            nn.Linear(embed_dim, 512),
            nn.ReLU(inplace=True),
            nn.Dropout(0.5),
            nn.Linear(512, num_classes),
        )

    def forward(self, x):
        # x: (B, T, C, H, W)
        b = x.shape[0]
        x = x.permute(0, 2, 1, 3, 4)
        feat = self.block2(self.pool1(self.block1(x)))
        seq = feat.permute(0, 2, 1, 3, 4).reshape(b, self.t_dim, -1)
        seq = self.pos_enc(self.proj(seq))
        seq = self.norm(self.encoder(seq))
        return self.head(seq.mean(dim=1))
