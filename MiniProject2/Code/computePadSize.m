function targetSize = computePadSize(T, cfg)
%COMPUTEPADSIZE  Common target size [HT WT] from IMAGE DIMENSIONS only (no labels).
%   Largest height / width in the dataset, rounded UP to a multiple of
%   cfg.padMultiple so the CNN's repeated 2x downsampling divides evenly.
targetSize = ceil([max(T.Height) max(T.Width)] / cfg.padMultiple) * cfg.padMultiple;
end
