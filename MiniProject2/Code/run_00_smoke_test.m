%% RUN_00_SMOKE_TEST  -- quick (~1-2 min) check that every building block works
%  Run this FIRST on your machine.  It does not create any result files.
%  It tests: header parser + reader, padding, metrics, CNN assembly and a
%  1-epoch training run through the datastore pipeline on 12 images.
clc; close all;
cfg = config_project();
fprintf('Dataset folder: %s\n', cfg.dataRoot);

%% 1. inventory + reader
T = scanDataset(cfg);
assert(height(T) == 200, 'Expected 200 images, found %d', height(T));
[cube, hdr] = readBilCube(T.File(1));
assert(size(cube, 3) == 168 && size(cube, 1) == hdr.lines && size(cube, 2) == hdr.samples);
fprintf('[ok] reader: %s -> %dx%dx%d\n', T.File(1), size(cube));
fprintf('     value range %g .. %g, wavelengths %.1f .. %.1f nm\n', min(cube(:)), max(cube(:)), hdr.wavelength(1), hdr.wavelength(end));

%% 2. padding
A = ones(5, 7, 3, 'single');
B = padToSize(A, 8, 10, 0);
assert(isequal(size(B), [8 10 3]) && sum(B(:)) == numel(A), 'padding changed pixels');
assert(isequal(B(2:6, 2:8, :), A), 'padding not balanced as expected');
threw = false;
try, padToSize(ones(9, 9, 3), 8, 8, 0); catch, threw = true; end
assert(threw, 'oversize image must raise an error');
fprintf('[ok] padding (balanced, preserves pixels, rejects oversize)\n');

%% 3. metrics on a toy example with a hand-computable answer
yT = categorical({'HDPE','HDPE','PET','PET','PP','PS'}, cfg.classNames);
yP = categorical({'HDPE','PET', 'PET','PET','PP','PP'}, cfg.classNames);
m = computeMetrics(yT, yP, cfg.classNames);
assert(abs(m.accuracy - 4/6) < 1e-12);
assert(abs(m.precision(2) - 2/3) < 1e-12 && abs(m.recall(2) - 1) < 1e-12);   % PET: TP2 FP1 FN0
assert(m.recall(4) == 0 && m.undefinedPrecision(4));                         % PS never predicted
fprintf('[ok] metrics (precision/recall/F1/undefined handling)\n');

%% 4. network + 1-epoch training through the datastore pipeline
prep.bandIdx = 1:10;  prep.numOriginalBands = 168;
prep.mu = double(mean(reshape(cube(:,:,1:10), [], 10), 1));
prep.sigma = double(std(reshape(cube(:,:,1:10), [], 10), 0, 1));
prep.targetSize = computePadSize(T, cfg);  prep.padValue = 0;  prep.classNames = cfg.classNames;
fprintf('     target size %s\n', mat2str(prep.targetSize));

idx = [];
for k = 1:4, idx = [idx; find(T.Class == cfg.classNames{k}, 3)]; end %#ok<AGROW>
Ts = T(idx, :);
Ts.Split = categorical(repmat("train", height(Ts), 1), {'train','val','test'});
Ts.Split([3 6 9 12]) = "val";            % one image per class in "val"
hp = cfg.hp;  hp.maxEpochs = 1;  hp.miniBatchSize = 4;
ds = makeDatastore(Ts.File, Ts.Class, prep, true);
d = read(ds);
assert(iscell(d) && isequal(size(d{1}), [prep.targetSize 10]) && iscategorical(d{2}));
fprintf('[ok] datastore sample: %s tensor + categorical label\n', mat2str(size(d{1})));
[net, info] = trainOneConfig(hp, Ts, prep, cfg, 1);
[pred, sc] = predictFiles(net, Ts.File, prep);
assert(size(sc, 2) == 4 && abs(sum(sc(1, :)) - 1) < 1e-4);
fprintf('[ok] 1-epoch training + prediction (scores sum to 1). Classes: %s\n', strjoin(cellstr(net.Layers(end).Classes)', ','));
fprintf('\nAll smoke tests passed. You can run run_01 ... run_07 (or run_all).\n');
