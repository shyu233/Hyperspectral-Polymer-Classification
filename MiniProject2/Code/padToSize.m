function out = padToSize(X, HT, WT, padValue)
%PADTOSIZE  Pad (never crop/resize) an H x W x C array to HT x WT x C.
%   Padding is balanced: the extra rows/columns are split between opposite
%   edges (the odd one goes to the bottom/right).  Original pixels are
%   copied unchanged into the centre; band order is untouched.

[H, W, C] = size(X);
if H > HT || W > WT
    error('padToSize:tooLarge', ...
          'Image %dx%d exceeds target %dx%d. Padding-only rule: it cannot be cropped or resized.', ...
          H, W, HT, WT);
end
top  = floor((HT - H) / 2);
left = floor((WT - W) / 2);
out  = padValue * ones(HT, WT, C, 'like', X);
out(top+1 : top+H, left+1 : left+W, :) = X;
end
