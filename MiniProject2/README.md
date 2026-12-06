# ME3101 Mini-Project 2 - CNN classification of hyperspectral polymer images (HDPE, PET, PP, PS)

Roll number: 2401ME57 - Name: Shreyas Das

## 1. Requirements
* MATLAB R2021b or newer recommended (code uses `trainNetwork`; `OutputNetwork` option needs R2021b+, older releases fall back automatically).
* Toolboxes: **Deep Learning Toolbox** (CNN, datastores), **Statistics and Machine Learning Toolbox** (`pca`, used by the supplied `reduceHypercubePCA.m`), **Image Processing Toolbox** (`imshow`, `mat2gray`; the optional cross-check uses `imhypercube`, skipped automatically if unavailable).
* A GPU is optional (`cfg.executionEnvironment`).

## 2. Dataset source and folder layout
Dataset: Resonon Pika IR line-scan hyperspectral images (168 bands, 900-1700 nm), 200 images (50 per polymer), supplied by the course instructor as `Dataset.zip`. It is **not** included in the submission ZIP. Unzip it so the layout is

```
<project>/
  Dataset/            <- put the unzipped dataset here (or edit cfg.dataRoot in Code/config_project.m)
    HDPE/ *.bil *.hdr
    PET/  *.bil *.hdr
    PP/   *.bil *.hdr
    PS/   *.bil *.hdr
  Code/  Model/  Results/Plots/  Report/
```
File names are `scanNNNN_fragMM`: every image is one fragment cropped from one scan. Class labels come only from the parent folder.

## 3. Execution order (set MATLAB's current folder to `Code/`)
| Step | Script | Task | Main outputs |
|---|---|---|---|
| 0 | `run_00_smoke_test` | (check) | console only |
| 1 | `run_01_inspect_data` | 1 | `Results/dataset_inventory.csv`, size/spectra/example plots |
| 2 | `run_02_prepare_data` | 2, 3 | `Model/preprocessing_settings.mat`, `Results/split_table.csv`, PCA plot |
| 3 | `run_03_check_datastores` | 4 | datastore checks + example inputs plot |
| 4 | `run_04_experiments` | 6 | `Results/experiment_results_*.csv/.mat`, comparison + curve plots, `metric_definitions.txt`, `best_config.mat` |
| 4b | `run_04b_hyperparameter_search` (optional) | 6 | `Results/hyperparameter_search_<grid|random|bayesopt>.csv/.png` (grid / random / Bayesian search, as in lecture example 4) |
| 5 | `run_05_train_final_cnn` | 5 | `Model/trained_cnn.mat`, final training curves |
| 6 | `run_06_evaluate_final` | 7 | confusion matrix, class-wise metrics, `final_model_results.csv`, `evaluation_summary.txt` |
| 7 | `run_07_demo_unseen_image` | 8 | `Results/Plots/unseen_image_prediction.png`, `unseen_image_source.txt` |

`run_all` runs steps 1-7 (not 4b; run that separately and set `saveAsBest = true` inside it if you want its winner to be the final model). Afterwards: `export_report_tables` (fills the LaTeX tables), compile `Report/report.tex`, then `make_submission_zip`.

Inference only (no refitting): `result = classify_unseen_image('path/to/image.bil')` (the matching `.hdr` must sit next to it).

## 4. Method summary
1. BIL/HDR -> cube (H x W x 168) with `readBilCube` (header parsed from the `.hdr`, cross-checked against `imhypercube`).
2. Stratified 70/15/15 split with seed 42, **grouped by (class, scan)** so fragments of one scan never straddle subsets.
3. ONE common set of 10 original bands: PCA on pooled **training** spectra (500 random pixels per training image) via the supplied `reduceHypercubePCA` (variance-weighted squared loadings, 95 % variance).
4. Per-band z-score using training pixels only; then **padding only** (balanced, constant 0 = training mean after z-score) to a fixed HT x WT (largest image rounded up to a multiple of 8). Nothing is cropped, resized or interpolated.
5. Datastore: `fileDatastore` + custom reader + `arrayDatastore` labels, combined. Training adds random flips only (`cfg.hp.augment`).
6. CNN (options named as in the course demo `deepldemo.m`): 3 x [conv3x3 - BatchNorm - ReLU - maxpool 2x2] -> global average pooling -> dropout -> FC(4) -> softmax; Adam, piecewise learning-rate drop, L2 weight decay. Optional: flatten head, extra FC layer, other optimizers.
7. Model selection on validation data only (13 controlled one-factor settings x 2 seeds, optional grid/random/Bayesian search); the test set is used once in `run_06`.

## 5. Configurable parameters (all in `Code/config_project.m`)
`dataRoot`, `seed`, `splitFractions`, `numBands`, `varianceThreshold`, `pcaPixelsPerImage`, `padMultiple`, `padValue`, CNN options `hp.*` (`convFilterSizes`, `convNumFilters`, `poolSize`, `stride`, `useGlobalAvgPool`, `fcLayerSize`, `useBatchNorm`, `useDropout`, `dropoutProb`, `l2`, `optimizer`, `initLearnRate`, `maxEpochs`, `miniBatchSize`, `validFrequency`, `shuffleMode`, `validationPatience`, `lrDropFactor`, `lrDropPeriod`, `augment`), `verboseLog`, `plotsMode`, `expRepeats`, `executionEnvironment`, `submissionName`. The search ranges of `run_04b` are in the options block at the top of that script.

## 6. Saved files
* `Model/trained_cnn.mat`: `net`, `hp`, `classNames`, `bandIdx`, `targetSize`, `mu`, `sigma`, `padValue`, `prep`, `trainInfo`.
* `Model/preprocessing_settings.mat`: `prep` (common band indices, PCA information, normalisation, target size, padding method, class mapping), split table `T`, `cfg`.

## 7. Reproducibility notes
Seeds are fixed (split, PCA sampling, weight initialisation/shuffling). Results can still differ slightly between MATLAB releases and CPU vs GPU.
