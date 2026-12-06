%% RUN_01_INSPECT_DATA  -- Task 1: read and inspect the hyperspectral data
%  * builds the inventory (class from the parent folder, scan/fragment ids, sizes)
%  * cross-checks our reader against the supplied helper (imhypercube)
%  * saves: image-size plot, representative images, pixel spectra
clc; close all;
cfg = config_project();
rng(cfg.seed);

T = scanDataset(cfg);
writetable(T(:, {'File','Class','ScanID','FragID','Height','Width','Bands'}), ...
           fullfile(cfg.resultsDir, 'dataset_inventory.csv'));

fprintf('Images found: %d\n', height(T));
disp(groupsummary(T, 'Class', {'min','max'}, {'Height','Width'}));
fprintf('Overall size range: H %d-%d, W %d-%d; all images have %d bands: %d\n', ...
    min(T.Height), max(T.Height), min(T.Width), max(T.Width), ...
    cfg.numOriginalBands, all(T.Bands == cfg.numOriginalBands));

%% Cross-check against the supplied helper (readfile.m uses imhypercube)
try
    hc = imhypercube(char(T.File(1)));
    ref = double(hc.DataCube);
    mine = double(readBilCube(T.File(1)));
    fprintf('Reader cross-check vs imhypercube: size equal = %d, max |difference| = %g\n', ...
        isequal(size(ref), size(mine)), max(abs(ref(:) - mine(:))));
catch ME
    fprintf('imhypercube cross-check skipped (%s)\n', ME.message);
end

%% Figure 1: image sizes
fig = figure('Position', [100 100 560 450]);  hold on;
mk = 'osd^';
for k = 1:numel(cfg.classNames)
    r = T.Class == cfg.classNames{k};
    plot(T.Width(r) + 0.3*(k-2.5), T.Height(r), mk(k), 'LineWidth', 1.1);
end
grid on; xlabel('Width (columns)'); ylabel('Height (rows)');
title('Image sizes differ -> padding is needed'); legend(cfg.classNames, 'Location', 'northwest');
saveFigure(fig, fullfile(cfg.plotsDir, 'image_size_distribution.png'));

%% Figure 2: one representative (median-area) image per class, pseudo-RGB
fig = figure('Position', [100 100 1000 280]);
for k = 1:numel(cfg.classNames)
    idx = find(T.Class == cfg.classNames{k});
    [~, o] = sort(T.Height(idx) .* T.Width(idx));
    i = idx(o(ceil(numel(o)/2)));
    cube = readBilCube(T.File(i));
    subplot(1, 4, k);  imshow(pseudoRGB(cube));
    [~, nm] = fileparts(char(T.File(i)));
    title(sprintf('%s  %s\n%dx%d px', cfg.classNames{k}, strrep(nm, '_', '\_'), size(cube,1), size(cube,2)), 'FontSize', 9);
end
sgtitle('Pseudo-RGB (bands 30/20/10) of a representative image per class');
saveFigure(fig, fullfile(cfg.plotsDir, 'representative_images.png'));

%% Figure 3: pixel spectral signatures (mean +/- std, plus single pixels)
[~, hdr] = readBilCube(T.File(1));
wl = hdr.wavelength;
cols = lines(4);
fig = figure('Position', [100 100 820 480]);  hold on;
for k = 1:numel(cfg.classNames)
    idx = find(T.Class == cfg.classNames{k});
    idx = idx(randperm(numel(idx), min(12, numel(idx))));
    P = [];
    for i = idx(:)'
        cube = readBilCube(T.File(i));
        flat = reshape(cube, [], size(cube, 3));
        P = [P; flat(randperm(size(flat,1), min(100, size(flat,1))), :)]; %#ok<AGROW>
    end
    mu = mean(P, 1);  sd = std(P, 0, 1);
    fill([wl fliplr(wl)], [mu - sd, fliplr(mu + sd)], cols(k, :), 'FaceAlpha', 0.15, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    plot(wl, mu, 'Color', cols(k, :), 'LineWidth', 2);
end
grid on; xlabel('Wavelength (nm)'); ylabel('Raw digital number');
title('Mean pixel spectrum per class (band = mean \pm 1 std over sampled pixels)');
legend(cfg.classNames, 'Location', 'southwest');
saveFigure(fig, fullfile(cfg.plotsDir, 'pixel_spectral_signatures.png'));
fprintf('Task 1 done. Plots saved in %s\n', cfg.plotsDir);
