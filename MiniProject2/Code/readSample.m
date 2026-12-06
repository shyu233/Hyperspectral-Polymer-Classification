function X = readSample(file, prep)
%READSAMPLE  Custom datastore reader: BIL/HDR file -> fixed-size 10-channel tensor.
%   A small in-memory cache avoids re-reading and re-processing the same
%   file in every epoch.  The cache key includes the preprocessing settings,
%   so changing bands/normalisation can never return stale data.
%   (Use  clear readSample  to empty the cache manually.)

persistent cache
if isempty(cache)
    cache = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
file = char(file);
key  = sprintf('%s|%s|%.6g|%.6g|%d|%d', file, mat2str(prep.bandIdx(:)'), ...
               sum(prep.mu), sum(prep.sigma), prep.targetSize(1), prep.targetSize(2));
if isKey(cache, key)
    X = cache(key);
    return
end
X = preprocessCube(readBilCube(file), prep);
cache(key) = X;
end
