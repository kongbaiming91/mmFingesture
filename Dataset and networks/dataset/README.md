# Dataset (5-Subject Public Sample Release)

The preprocessed 5-subject sample dataset (`S01`–`S05`, **2,888 unique samples**, all **60/60 gesture categories** covered per subject) is hosted under GitHub Releases:

- **Release Page:** https://github.com/kongbaiming91/mmFingesture/releases/tag/sample-v1.0.0

| File | Size (MB) | Samples | Categories | SHA-256 |
| :--- | :---: | :---: | :---: | :--- |
| [`mmFingesture_S01.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S01.pkl.gz) | 88.59 | 591 | 60/60 | `4957e56419a72d856b4e0f81c32380965338063d6e38415d62abb78e942ea155` |
| [`mmFingesture_S02.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S02.pkl.gz) | 85.93 | 567 | 60/60 | `c0c81f5dc1c10f1b980fd19332e7eec7f171b08d961d24223ef63766f8126288` |
| [`mmFingesture_S03.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S03.pkl.gz) | 86.48 | 583 | 60/60 | `21de5eeb224996098b7688d2cea8f8627806744ab99a4f5686004c10b4d7f14c` |
| [`mmFingesture_S04.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S04.pkl.gz) | 85.74 | 574 | 60/60 | `165507d4221934cb2b0d9d3c9a15eeda07ac67378387b952f690fc19c25470d3` |
| [`mmFingesture_S05.pkl.gz`](https://github.com/kongbaiming91/mmFingesture/releases/download/sample-v1.0.0/mmFingesture_S05.pkl.gz) | 86.33 | 573 | 60/60 | `c138edb6d82728ea14bdfd545215774b54234618b8a43b1bdb84683d908729eb` |

## Verification

```bash
python verify_sample_dataset.py --data-dir /path/to/downloaded_files
```
