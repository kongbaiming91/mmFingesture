#!/usr/bin/env python3
"""Verify downloaded mmFingesture 5-subject sample release files (.pkl.gz)."""

import argparse
import glob
import gzip
import hashlib
import os
import pickle
import numpy as np

EXPECTED_RAM_SHAPE = (25, 25, 128)
EXPECTED_ATM_SHAPE = (128, 25)


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def verify_directory(data_dir: str) -> None:
    files = sorted(glob.glob(os.path.join(data_dir, "mmFingesture_S*.pkl.gz")))
    if not files:
        raise FileNotFoundError(f"No mmFingesture_S*.pkl.gz files found in {data_dir}")

    total_samples = 0
    seen_hashes = set()
    seen_ids = set()

    print(f"{'File':<26} {'MB':>8} {'Samples':>8} {'Classes':>8}  SHA-256")
    for path in files:
        size_mb = os.path.getsize(path) / 1e6
        digest = sha256_file(path)
        with gzip.open(path, "rb") as f:
            samples = pickle.load(f)

        classes = set()
        for item in samples:
            ram = item["features"]["ram"]
            atm = item["features"]["atm"]
            label = item["label"]
            sid = item["sample_id"]

            assert isinstance(ram, np.ndarray) and ram.shape == EXPECTED_RAM_SHAPE and ram.dtype == np.float32
            assert isinstance(atm, np.ndarray) and atm.shape == EXPECTED_ATM_SHAPE and atm.dtype == np.float32
            assert np.isfinite(ram).all() and np.isfinite(atm).all(), f"NaN/Inf in {sid}"
            assert isinstance(label, int) and 0 <= label <= 59, f"Invalid label {label} in {sid}"
            assert sid not in seen_ids, f"Duplicate sample_id {sid}"
            seen_ids.add(sid)

            ch = hashlib.sha256(ram.tobytes() + atm.tobytes()).hexdigest()
            assert ch not in seen_hashes, f"Duplicate tensor content in {sid}"
            seen_hashes.add(ch)
            classes.add(label)

        total_samples += len(samples)
        print(f"{os.path.basename(path):<26} {size_mb:>8.2f} {len(samples):>8} {len(classes):>5}/60  {digest}")

    print(f"\nPASS: {len(files)} subject files verified, {total_samples:,} unique samples, 0 NaN/Inf, 0 duplicates.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Verify mmFingesture sample .pkl.gz files.")
    parser.add_argument("--data-dir", type=str, required=True, help="Directory containing mmFingesture_S*.pkl.gz")
    args = parser.parse_args()
    verify_directory(args.data_dir)
