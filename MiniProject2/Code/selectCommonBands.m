function sel = selectCommonBands(Ttrain, cfg)
%SELECTCOMMONBANDS  ONE common set of original bands, from TRAINING images only.
%   1. From every training image draw cfg.pcaPixelsPerImage random pixel
%      spectra (equal contribution per image, big images do not dominate).
%   2. Stack them into one pooled "cube" (N x 1 x 168).
%   3. Call the supplied reduceHypercubePCA on it: PCA on the spectra, rank
%      bands by variance-weighted squared loadings, keep the top cfg.numBands.
%   The returned indices are then reused for train/val/test/unseen images.

rng(cfg.seed + 1, 'twister');
n = height(Ttrain);
parts = cell(n, 1);
for i = 1:n
    cube = readBilCube(Ttrain.File(i));
    [H, W, B] = size(cube);
    flat = reshape(cube, H*W, B);
    take = randperm(H*W, min(cfg.pcaPixelsPerImage, H*W));
    parts{i} = flat(take, :);
end
X = double(cat(1, parts{:}));                    % N x 168 pooled training spectra
pooled = reshape(X, [], 1, size(X, 2));          % N x 1 x 168 (what the helper expects)

[~, bandIdx, importance, explained] = ...
    reduceHypercubePCA(pooled, cfg.numBands, cfg.varianceThreshold);

[~, hdr] = readBilCube(Ttrain.File(1));
sel.bandIdx           = bandIdx(:)';
sel.importance        = importance(:);
sel.explained         = explained(:);
sel.wavelength        = hdr.wavelength(:)';
sel.selectedWavelength= hdr.wavelength(bandIdx(:)');
sel.numPixelsUsed     = size(X, 1);
sel.numTrainImages    = n;
sel.varianceThreshold = cfg.varianceThreshold;
sel.numPCsUsed        = find(cumsum(explained) >= cfg.varianceThreshold - 1e-10, 1, 'first');
end
