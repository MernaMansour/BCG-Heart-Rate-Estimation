# Comparative Analysis of Heart Rate Estimation from BCG Signals Using R and Julia

## Overview

This Advanced Biostatistics project implements a heart rate estimation workflow for ballistocardiography (BCG) recordings in R and Julia. Estimated heart rates are compared with reference measurements using statistical error, correlation and agreement metrics. The two implementations use the same signal-processing methodology to assess numerical consistency and computational performance.

## Repository structure

```text
R/                 # R implementation and language comparison script
Julia/             # Julia implementation and package installation script
README.md          # Documentation
.gitignore         # Excludes local datasets and generated results
```

## Dataset

Obtain the dataset from the [dataset publication](https://doi.org/10.1038/s41597-024-03950-5). The dataset is not distributed with this repository. The full-data loader expects the following layout:

```text
data/
  01/
    BCG/01_20231104_BCG.csv
    Reference/RR/01_20231104_RR.csv
  02/...
```

The BCG file contains signal amplitudes, the initial timestamp in milliseconds and sampling frequency. The corresponding RR file contains reference heart rates and timestamps. The current implementation matches files by recording identifier; recordings without matching references cannot contribute to paired accuracy metrics.

## Methodology

1. Read the BCG signal and reconstruct timestamps using its native sampling frequency.
2. Detect movement-contaminated windows.
3. Apply cardiac band-pass filtering (2.5–5 Hz).
4. Interpolate the filtered signal to 50 Hz and apply four-level MODWT/MRA using the bior3.9 wavelet; select the smooth component.
5. Detect peaks and estimate heart rate in 10-second windows using HR = 60000 / mean interbeat interval (milliseconds).
6. Mask windows classified as unsuitable and match estimated HR to reference HR.
7. Calculate subject-level and pooled statistics and generate agreement plots.

## Requirements

- Linux or another environment with R and Julia installed.
- R: base R and its standard packages.
- Julia: CSV, DataFrames and Plots, plus the standard libraries imported by the source files.

Install the Julia packages from the repository root:

```bash
cd Julia
julia install_packages.jl
cd ..
```

## Running the full dataset

From the repository root, set the dataset path to your own local directory:

```bash
export DATASET=/mnt/hgfs/biostatistics/dataset/dataset/data
```

### R

```bash
cd R
mkdir -p ../results/R
Rscript main.R full "$DATASET" ../results/R
cd ..
```

### Julia

```bash
cd Julia
mkdir -p ../results/Julia
julia main.jl full "$DATASET" ../results/Julia
cd ..
```

To process only Subject 01, replace `"$DATASET"` with `"$DATASET/01"` and use separate output directories to avoid overwriting full-dataset results.

## Statistical evaluation

| Metric | Interpretation |
|---|---|
| MAE (BPM) | Average absolute estimation error |
| RMSE (BPM) | Error magnitude emphasizing larger errors |
| MAPE (%) | Average absolute relative error |
| Pearson r | Strength and direction of linear association |
| P-value | Evidence against zero population correlation under test assumptions |
| Linear regression | Estimated versus reference HR relationship |
| Bland–Altman | Mean bias and limits of agreement (bias ± 1.96 SD) |

Evaluate both implementations on the same valid paired windows. Identical estimates are expected when numerical implementations are equivalent; this does not establish accuracy against the reference. Repeated windows within subjects may violate the independence assumptions of ordinary correlation significance tests and conventional agreement analysis.

## Outputs

Each language writes its results to its own output folder:

- `window_results.csv`: subject, recording, window start, estimated HR, reference HR, movement flag and recording elapsed time.
- `subject_metrics.csv`: evaluation by subject.
- `pooled_metrics.csv`: pooled evaluation.
- `regression.png`: estimated versus reference HR.
- `bland_altman.png`: agreement plot.
- `errors.txt`: recording-level processing errors in full mode.

## Compare the implementations

From the repository root:

```bash
cd R
Rscript compare_languages.R ../results/R/window_results.csv ../results/Julia/window_results.csv
```

The comparison script matches windows by subject, recording and start timestamp, reports metrics on common valid pairs and compares recorded processing times. For a fair runtime comparison, use the same machine, input and configuration; account for Julia compilation overhead. No benchmark results are asserted here.

## References and attribution

- Dataset publication: https://doi.org/10.1038/s41597-024-03950-5
- Reference algorithm: https://codeocean.com/capsule/1398208/tree

This repository is intended for academic use. Add the project team names and required attribution, and verify redistribution permissions before making the repository public.

