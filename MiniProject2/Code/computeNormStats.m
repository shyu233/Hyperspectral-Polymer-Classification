function [mu, sigma] = computeNormStats(Ttrain, bandIdx)
%COMPUTENORMSTATS  Per-band mean and std over ALL real pixels of TRAINING images.
%   Only the selected bands are used and padding is NOT included (the
%   statistics are computed before any padding exists).  Running sums keep
%   memory small.

B = numel(bandIdx);
n = 0; s1 = zeros(1, B); s2 = zeros(1, B);
for i = 1:height(Ttrain)
    cube = readBilCube(Ttrain.File(i));
    X = double(reshape(cube(:, :, bandIdx), [], B));
    n  = n + size(X, 1);
    s1 = s1 + sum(X, 1);
    s2 = s2 + sum(X.^2, 1);
end
mu    = s1 / n;
sigma = sqrt(max(s2 / n - mu.^2, 0));
sigma(sigma < eps) = 1;                 % guard against constant bands
end
