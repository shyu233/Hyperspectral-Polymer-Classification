# Hyperspectral Polymer Classification (CNN)

**Course:** ME3101 Mini-Project 2 | **Author:** Shreyas Das (2401ME57)

A MATLAB deep learning pipeline for classifying hyperspectral line-scan images (168 bands, 900–1700 nm) across four polymer classes: **HDPE**, **PET**, **PP**, and **PS**.

## Requirements
* **MATLAB:** R2021b or newer recommended
* **Toolboxes:** Deep Learning Toolbox, Statistics and Machine Learning Toolbox, Image Processing Toolbox (optional GPU support)

## Setup & Directory Layout
Unzip the instructor-provided dataset (`Dataset.zip`, 200 `.bil`/`.hdr` image pairs) into the project root (or update `cfg.dataRoot` in `Code/config_project.m`):

```text
<project>/
├── Dataset/          # Unzipped dataset (HDPE/, PET/, PP/, PS/)
├── Code/             # MATLAB scripts & config_project.m
├── Model/            # Saved preprocessing settings & trained CNN
├── Results/Plots/    # Metrics, CSV logs, and evaluation figures
└── Report/           # LaTeX report source
