function X = preprocessCube(cube, prep)
%PREPROCESSCUBE  H x W x 168 raw cube -> HT x WT x 10 CNN input.
%   Order of operations (identical for training, validation, test, unseen):
%     1. keep the common selected bands (original order preserved)
%     2. z-score each band with the TRAINING mean/std
%     3. pad with prep.padValue (0 = training mean) to the fixed target size

if size(cube, 3) ~= prep.numOriginalBands
    error('preprocessCube:bands', 'Expected %d bands, got %d.', ...
          prep.numOriginalBands, size(cube, 3));
end
X  = single(cube(:, :, prep.bandIdx));
mu = reshape(single(prep.mu),    1, 1, []);
sg = reshape(single(prep.sigma), 1, 1, []);
X  = (X - mu) ./ sg;
X  = padToSize(X, prep.targetSize(1), prep.targetSize(2), prep.padValue);
end
