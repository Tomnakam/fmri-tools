# fmri-utils

Utilities for fMRI data handling and preprocessing.

## Contents

- `BIDSorganizer.m` : MATLAB script for organizing data into BIDS format
- `movie_QC.py` : Python script for generating a functional QC movie from fMRI data

## Usage

### BIDSorganizer
```matlab
BIDSorganizer
```

### movie_QC

Generates an MP4 QC movie by concatenating all `run-*_space-T1w_desc-preproc_bold` volumes for a given subject and session.

**Requirements:** `nibabel`, `nilearn`, `numpy`, `matplotlib`, `imageio`, `imageio-ffmpeg`

Edit the settings at the top of the script before running:

```python
DERIVATIVES_ROOT = Path("derivatives")  # path to BIDS derivatives folder
SUB_ID = 1   # subject number  (1 → sub-01)
SES_ID = 1   # session number  (1 → ses-01)
TR_SAMPLING = 10  # keep every N-th TR (1 = all TRs)
```

Then run:

```bash
python movie_QC.py
```

Output is saved as `derivatives/sub-XX_ses-XX_allruns_T1w_gmean_ds2.0mm_qc.mp4`.