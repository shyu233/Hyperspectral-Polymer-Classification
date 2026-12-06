function ds = makeDatastore(files, labels, prep, augment)
%MAKEDATASTORE  Datastore yielding {HT x WT x 10 tensor, categorical label}.
%   fileDatastore + custom reader  -> tensors
%   arrayDatastore                 -> labels
%   combine                        -> {tensor, label} pairs, as trainNetwork expects
files = cellstr(files(:));
fds = fileDatastore(files, 'ReadFcn', @(f) readSample(f, prep), ...
                    'UniformRead', true, 'FileExtensions', '.bil');
lds = arrayDatastore(labels(:));
ds  = combine(fds, lds);
if nargin > 3 && augment
    ds = transform(ds, @augmentSample);
end
end
