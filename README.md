# fmri-utils

Utilities for fMRI data handling, BIDS organisation, and quality control.

---

## Contents

| File | Language | Purpose |
|---|---|---|
| `BIDSorganizer.m` | MATLAB | Organise raw scanner output into a BIDS directory tree |
| `movie_QC.py` | Python | Generate a functional QC movie from fMRIPrep derivatives |

---

## BIDSorganizer.m

Converts raw scanner files into a BIDS-compliant folder structure under `data/BIDS/`.

### What it does

1. **Creates the folder tree** — `data/BIDS/sub-XX/ses-XX/{anat,func,fmap}/` for each session.
2. **Writes `dataset_description.json`** (BIDS 1.9.0).
3. **Anatomical (anat)** — expects MP2RAGE output files (`*T1*.nii/json`). Copies the UNI-DEN image as `sub-XX_ses-XX_T1w.nii`. Can be skipped with `skipT1=1`.
4. **Functional (func)** — finds all `*RUN*_N.nii/json` files, sorts them by trailing number, and copies them as `sub-XX_ses-XX_task-<name>_run-XX_bold.nii`.
5. **Fieldmaps (fmap)** — finds AP (`*AP*`) and PA (`*PA_T*`) files, updates the `IntendedFor` field in each JSON using the `fmap_to_func` mapping, and copies them as `dir-AP/PA` EPI files.

### Inputs (interactive prompts)

| Prompt | Description | Example |
|---|---|---|
| `sub` | Subject number | `1` → `sub-01` |
| `ses` | Session number(s) | `[1 2 3]` |
| `skipT1` | Skip anatomical copy | `0` = include, `1` = skip |
| `task name` | BIDS task label | `objectopy` |

### fmap → func mapping

Edit `fmap_to_func` in the script to define which functional runs each fieldmap covers:

```matlab
fmap_to_func = {
    [1,2,3]    % fmap 1 is intended for func runs 1,2,3
    [4,5,6]    % fmap 2 is intended for func runs 4,5,6
    ...
};
```

### Expected input file naming

| Modality | Pattern |
|---|---|
| T1w (MP2RAGE) | `*T1*INV1*.nii`, `*T1*INV2*.nii`, `*T1*UNI*.nii`, `*T1*UNI-DEN*.nii` |
| BOLD | `*RUN*_N.nii` / `*RUN*_N.json` |
| Fieldmap AP | `*AP*_N.nii` / `*AP*_N.json` |
| Fieldmap PA | `*PA_T*_N.nii` / `*PA_T*_N.json` |

### Usage

Run from the directory containing your raw scanner files:

```matlab
BIDSorganizer
```

---

## movie_QC.py

Generates an MP4 quality-control movie from fMRIPrep-preprocessed BOLD data (`space-T1w`).  
All runs for a given subject and session are concatenated in order into a single video.

### What it does

1. Looks in `derivatives/sub-XX/ses-XX/func/` for all `run-*_space-T1w_desc-preproc_bold.nii.gz` files.
2. Sorts them by run index.
3. For each sampled TR: resamples to isotropic voxels (preserving orientation), normalises signal by the in-brain mean, renders an ortho slice, and streams the frame directly to the video — no intermediate PNG files are written.
4. Saves the result as an MP4 in the derivatives root.

### Requirements

```bash
pip install nibabel nilearn numpy matplotlib imageio imageio-ffmpeg
```

### Settings

Edit the block at the top of the script before running:

```python
DERIVATIVES_ROOT = Path("derivatives")  # path to BIDS derivatives folder
SUB_ID      = 1    # subject number  (1  → sub-01)
SES_ID      = 1    # session number  (1  → ses-01)
TR_SAMPLING = 10   # keep every N-th TR  (1 = all TRs, slower)
FPS         = 10   # output video frames per second
TARGET_RES_MM = 2.0  # resample to this isotropic resolution (mm)
```

### Usage

```bash
python movie_QC.py
```

Output is saved as:

```
derivatives/sub-01_ses-01_allruns_T1w_gmean_ds2.0mm_qc.mp4
```
