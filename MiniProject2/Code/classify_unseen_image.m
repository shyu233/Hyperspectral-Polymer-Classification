function result = classify_unseen_image(bilFile, outPng)
%CLASSIFY_UNSEEN_IMAGE  Predict HDPE / PET / PP / PS for a new .bil/.hdr pair.
%   result = classify_unseen_image('path/to/image.bil')
%   result = classify_unseen_image('path/to/image.bil', 'figure.png')
%
%   Uses ONLY saved objects: Model/trained_cnn.mat and
%   Model/preprocessing_settings.mat (common band indices, normalisation,
%   target size, padding value).  PCA is NOT refitted, the CNN is NOT retrained.
%   The matching .hdr must be in the same folder as the .bil.
%   Images larger than the target size are reported and rejected (padding only).

codeDir  = fileparts(mfilename('fullpath'));
rootDir  = fileparts(codeDir);
modelDir = fullfile(rootDir, 'Model');
if nargin < 2 || isempty(outPng)
    plotsDir = fullfile(rootDir, 'Results', 'Plots');
    if ~isfolder(plotsDir), mkdir(plotsDir); end
    outPng = fullfile(plotsDir, 'unseen_image_prediction.png');
end

M = load(fullfile(modelDir, 'trained_cnn.mat'), 'net');
P = load(fullfile(modelDir, 'preprocessing_settings.mat'), 'prep');
net = M.net;  prep = P.prep;

[cube, ~] = readBilCube(bilFile);
[H, W, B] = size(cube);
result.file = char(bilFile);
result.imageSize = [H W B];
result.targetSize = prep.targetSize;
result.usedBands = prep.bandIdx;

if B ~= prep.numOriginalBands
    error('classify_unseen_image:bands', 'Image has %d bands; the model expects %d.', B, prep.numOriginalBands);
end
if H > prep.targetSize(1) || W > prep.targetSize(2)
    msg = sprintf(['REJECTED: image is %d x %d but the established target size is %d x %d. ' ...
                   'Only padding is allowed (no crop/resize), so it cannot be classified ' ...
                   'without retraining with a larger target size.'], H, W, prep.targetSize);
    warning('classify_unseen_image:tooLarge', '%s', msg);
    result.status = 'rejected_too_large';  result.predictedClass = '';  result.scores = [];
    result.message = msg;
    return
end

X = preprocessCube(cube, prep);            % same bands, normalisation, padding as training
scores = predict(net, X);                  % 1 x 4 softmax probabilities
classes = net.Layers(end).Classes;
[pmax, idx] = max(scores);

result.status = 'ok';
result.predictedClass = char(classes(idx));
result.confidence = pmax;
result.scores = table(cellstr(classes), scores(:), 'VariableNames', {'Class', 'Score'});
result.message = '';

fprintf('Image %s (%dx%d) -> predicted %s (score %.3f)\n', result.file, H, W, result.predictedClass, pmax);
disp(result.scores);

fig = figure('Position', [100 100 900 360]);
subplot(1, 2, 1);  imshow(pseudoRGB(cube));
[~, nm] = fileparts(char(bilFile));
title(sprintf('%s  (%dx%d, padded to %dx%d)', strrep(nm, '_', '\_'), H, W, prep.targetSize), 'FontSize', 10);
subplot(1, 2, 2);
b = bar(scores, 'FaceColor', 'flat');
for k = 1:numel(scores), b.CData(k, :) = [0.6 0.6 0.6]; end
b.CData(idx, :) = [0.85 0.2 0.2];
set(gca, 'XTickLabel', cellstr(classes), 'FontSize', 11);  ylim([0 1.1]);  grid on;
ylabel('CNN score (softmax)');
for k = 1:numel(scores), text(k, scores(k) + 0.04, sprintf('%.3f', scores(k)), 'HorizontalAlignment', 'center'); end
title(sprintf('Predicted: %s', result.predictedClass), 'FontSize', 12);
saveFigure(fig, outPng);
end
