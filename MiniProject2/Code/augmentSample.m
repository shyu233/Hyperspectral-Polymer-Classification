function out = augmentSample(data)
%AUGMENTSAMPLE  Training-only augmentation: random vertical / horizontal flip.
%   Only rearranges pixels of the already padded tensor (no new values, no
%   interpolation, no cropping).  data = {X, label}.
X = data{1};
if rand > 0.5, X = flip(X, 1); end
if rand > 0.5, X = flip(X, 2); end
out = {X, data{2}};
end
