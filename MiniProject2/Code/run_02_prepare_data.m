%% RUN_02_PREPARE_DATA  -- Tasks 2 and 3
%  split (grouped+stratified) -> PCA band selection on TRAIN only ->
%  normalisation statistics (TRAIN only) -> padding size -> save settings.
clc; close all;
cfg = config_project();

%% Task 2a: stratified, leakage-free split
T = scanDataset(cfg);
T = splitDatasetGrouped(T, cfg);
writetable(T(:, {'File','Class','ScanID','FragID','GroupKey','Height','Width','Split'}), ...
           fullfile(cfg.resultsDir, 'split_table.csv'));
Ttrain = T(T.Split == "train", :);

%% Task 2b: ONE common set of 10 bands from TRAINING spectra only
sel = selectCommonBands(Ttrain, cfg);
fprintf('\nSelected bands (1-based): %s\n', mat2str(sel.bandIdx));
fprintf('Their wavelengths (nm)  : %s\n', mat2str(round(sel.selectedWavelength)));
fprintf('PCs used for ranking: %d (>= %g%% variance); first 5 PCs explain %s %%\n', ...
        sel.numPCsUsed, cfg.varianceThreshold, mat2str(round(sel.explained(1:5)', 1)));
plotPCA(sel, fullfile(cfg.plotsDir, 'pca_explained_variance.png'));

%% Task 2c: normalisation statistics (training pixels, selected bands, no padding)
[mu, sigma] = computeNormStats(Ttrain, sel.bandIdx);

%% Task 3: padding target from image dimensions only
targetSize = computePadSize(T, cfg);
fprintf('Target size: %d x %d (largest image %d x %d)\n', targetSize, max(T.Height), max(T.Width));

%% Collect everything the later steps (and inference) need
prep.bandIdx           = sel.bandIdx;
prep.mu                = mu;
prep.sigma             = sigma;
prep.targetSize        = targetSize;
prep.padValue          = cfg.padValue;
prep.padMethod         = ['balanced constant padding (floor(extra/2) at top/left, rest at ' ...
                          'bottom/right) with value ' num2str(cfg.padValue) ...
                          ' applied AFTER z-score normalisation; no crop/resize/interpolation'];
prep.normalization     = 'per-band z-score, mean/std from training pixels of the selected bands';
prep.classNames        = cfg.classNames;
prep.numOriginalBands  = cfg.numOriginalBands;
prep.wavelength        = sel.wavelength;
prep.selectedWavelength= sel.selectedWavelength;
prep.pca.explained     = sel.explained;
prep.pca.importance    = sel.importance;
prep.pca.numPCsUsed    = sel.numPCsUsed;
prep.pca.varianceThreshold = sel.varianceThreshold;
prep.pca.numPixelsUsed = sel.numPixelsUsed;
prep.pca.numTrainImages= sel.numTrainImages;
prep.seed              = cfg.seed;

%% Sanity checks of the preprocessing
ex = readBilCube(Ttrain.File(1));
X  = preprocessCube(ex, prep);
assert(isequal(size(X), [targetSize numel(sel.bandIdx)]), 'wrong output size');
[H, W, ~] = size(ex);
top = floor((targetSize(1) - H) / 2);  left = floor((targetSize(2) - W) / 2);
core = X(top+1:top+H, left+1:left+W, :);
expect = (single(ex(:, :, sel.bandIdx)) - reshape(single(mu), 1, 1, [])) ./ reshape(single(sigma), 1, 1, []);
assert(isequal(core, expect), 'original pixels were altered by padding!');
assert(all(X(1, :, :) == prep.padValue, 'all') || top == 0, 'padding value wrong');
fprintf('Padding check passed: original %dx%d pixels sit unchanged inside %dx%d.\n', H, W, targetSize);

save(fullfile(cfg.modelDir, 'preprocessing_settings.mat'), 'prep', 'T', 'cfg');
fprintf('Saved Model/preprocessing_settings.mat\n');
