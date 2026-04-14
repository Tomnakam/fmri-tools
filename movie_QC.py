# -*- coding: utf-8 -*-
"""
Functional QC movie generator
Looks in derivatives/sub-{SUB_ID}/ses-{SES_ID}/func/ for all
run-*_space-T1w_desc-preproc_bold NIfTI files, sorts them by run index,
and concatenates their volumes into a single QC movie.
"""

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

from pathlib import Path
import numpy as np
import nibabel as nib
from nilearn import plotting, image as nimg
from nilearn.masking import compute_epi_mask
import io
import imageio

# =========================================================
# User settings — edit these before running
# =========================================================
DERIVATIVES_ROOT = Path("derivatives")  # Path to the BIDS derivatives root
SUB_ID = 1   # Subject number  (1  → sub-01)
SES_ID = 1   # Session number  (1  → ses-01)

# Sampling rate: keep every N-th TR when writing frames.
# 1  = every TR (slow, large video)
# 10 = every 10th TR (faster, smaller video)
TR_SAMPLING = 10

FPS          = 10               # Output video frames per second
MODE         = "ortho"          # Slice display mode: "ortho" | "z"
CUT_COORDS   = None            # None = auto-select slices from image centre of mass
                                # For MNI-space images you can use e.g. (0, -20, 20)
CMAP         = "gray"
BLACK_BG     = True
EPS          = 1e-6             # Small constant to avoid division by zero
VMAX_FIXED   = 1.3             # Upper colorbar limit after GM-mean normalisation
TARGET_RES_MM = 2.0            # Resample all volumes to this isotropic resolution (mm)
# =========================================================

import re

# ========= Build explicit BIDS path and discover all runs =========
sub_label = f"sub-{SUB_ID:02d}"
ses_label = f"ses-{SES_ID:02d}"
func_dir  = DERIVATIVES_ROOT / sub_label / ses_label / "func"

if not func_dir.is_dir():
    raise FileNotFoundError(f"func directory not found: {func_dir.resolve()}")

BOLD_PATTERN = f"{sub_label}_{ses_label}_*run-*_space-T1w_desc-preproc_bold.nii.gz"
files = sorted(
    func_dir.glob(BOLD_PATTERN),
    key=lambda p: int(m.group(1)) if (m := re.search(r"run-(\d+)", p.name)) else 0,
)

if not files:
    raise FileNotFoundError(
        f"No files matching '{BOLD_PATTERN}' found in: {func_dir.resolve()}"
    )

print(f"[INFO] Found {len(files)} file(s):")
for f in files:
    print(f"       {f}")

# ========= Build EPI brain mask from the first file =========
mask_img_native = compute_epi_mask(nib.load(str(files[0])))

# ========= Build resampling function for consistent voxel size =========
# Preserve the image's original orientation and origin; only rescale voxel size.
def _iso_affine(vol_img):
    A = vol_img.affine.copy()
    vox_sizes = np.linalg.norm(A[:3, :3], axis=0)   # current voxel sizes
    scale = TARGET_RES_MM / vox_sizes                # per-axis scale factors
    A[:3, :3] = A[:3, :3] * scale                   # rescale columns, keep rotation + origin
    return A

def downsample(vol_img):
    return nimg.resample_img(
        vol_img,
        target_affine=_iso_affine(vol_img),
        interpolation="continuous",
        force_resample=True,
        copy_header=True,
    )

# ========= Open video writer (frames go directly to MP4, no PNGs on disk) =========
out_mp4 = DERIVATIVES_ROOT / f"{sub_label}_{ses_label}_allruns_T1w_gmean_ds{TARGET_RES_MM}mm_qc.mp4"
writer = imageio.get_writer(str(out_mp4), fps=FPS, codec="libx264", format="FFMPEG", macro_block_size=1)

frame_idx = 0

for nii_path in files:
    img = nib.load(str(nii_path))
    if img.ndim != 4:
        raise ValueError(f"{nii_path.name} is not a 4D volume.")
    T = img.shape[3]

    try:
        label = str(nii_path.relative_to(DERIVATIVES_ROOT))
    except ValueError:
        label = nii_path.name

    run_tag = re.search(r"run-\d+", nii_path.name)
    run_tag = run_tag.group(0) if run_tag else "run-?"
    print(f"[INFO] {label}  ({run_tag})  T={T}, sampling every {TR_SAMPLING} TR(s)")

    for t in range(0, T, TR_SAMPLING):
        # Extract a single volume and resample to target resolution
        vol_native = nimg.index_img(img, t)
        vol_ds = downsample(vol_native)

        # Resample brain mask to the same voxel grid as the downsampled volume
        mask_ds = nimg.resample_to_img(
            mask_img_native, vol_ds,
            interpolation="nearest",
            force_resample=True,
            copy_header=True,
        )
        mask = mask_ds.get_fdata().astype(bool)

        # Normalise signal by the in-brain mean (GM-mean normalisation)
        arr = vol_ds.get_fdata().astype(np.float32)
        mean_inbrain = arr[mask].mean() if mask.any() else arr.mean()
        norm = arr / (mean_inbrain + EPS)
        norm_img = nib.Nifti1Image(norm, vol_ds.affine, vol_ds.header)

        # Render to an in-memory PNG buffer, read as numpy array, write to video
        display = plotting.plot_img(
            norm_img,
            display_mode=MODE,
            cut_coords=CUT_COORDS,
            cmap=CMAP,
            black_bg=BLACK_BG,
            colorbar=True,
            vmin=0,
            vmax=VMAX_FIXED,
            title=f"{nii_path.parent.parent.name}  {run_tag}  TR {t+1}/{T}",
        )
        buf = io.BytesIO()
        display.savefig(buf)
        display.close()
        plt.close("all")
        buf.seek(0)
        writer.append_data(imageio.v2.imread(buf))
        frame_idx += 1

writer.close()
print(f"[INFO] {frame_idx} frames written")
print("[DONE]", out_mp4)
