function rgb = pseudoRGB(cube, bands)
%PSEUDORGB  Display image from three bands (default 30/20/10 as in readfile.m).
if nargin < 2, bands = [30 20 10]; end
rgb = cat(3, mat2gray(cube(:,:,bands(1))), mat2gray(cube(:,:,bands(2))), mat2gray(cube(:,:,bands(3))));
end
