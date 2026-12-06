function cfg = config_project()
%CONFIG_PROJECT  Single place for every adjustable setting of the project.
%   Every script starts with  cfg = config_project();  so changing a value
%   here changes it everywhere (paths, seed, split, PCA, padding, CNN, ...).

codeDir = fileparts(mfilename('fullpath'));
cfg.codeDir     = codeDir;
cfg.projectRoot = fileparts(codeDir);

%% ---------------- Paths ----------------
% The dataset folder must contain the four class folders HDPE, PET, PP, PS.
% The first candidate below that contains all four is used automatically.
% To force a location, uncomment and edit the override line.
cands = {fullfile(cfg.projectRoot, 'Dataset'), ...
         fullfile(cfg.projectRoot, '..', 'Dataset'), ...
         fullfile(cfg.projectRoot, 'Data'), ...
         pwd};
cfg.dataRoot = cands{1};
for i = 1:numel(cands)
    if isfolder(fullfile(cands{i}, 'HDPE')) && isfolder(fullfile(cands{i}, 'PET')) && ...
       isfolder(fullfile(cands{i}, 'PP'))   && isfolder(fullfile(cands{i}, 'PS'))
        cfg.dataRoot = cands{i};
        break
    end
end

cfg.dataRoot = 'C:\Users\DELL\Downloads\Dataset';   

cfg.modelDir   = fullfile(cfg.projectRoot, 'Model');
cfg.resultsDir = fullfile(cfg.projectRoot, 'Results');
cfg.plotsDir   = fullfile(cfg.resultsDir, 'Plots');
cfg.reportDir  = fullfile(cfg.projectRoot, 'Report');

dirs = {cfg.modelDir, cfg.resultsDir, cfg.plotsDir, cfg.reportDir};
for i = 1:numel(dirs)
    if ~isfolder(dirs{i}), mkdir(dirs{i}); end
end

%% ---------------- Data / labels ----------------
cfg.classNames = {'HDPE', 'PET', 'PP', 'PS'};   % fixed class order (= score order)
cfg.numOriginalBands = 168;

%% ---------------- Split (Task 2) ----------------
cfg.seed           = 42;                % fixed random seed for split, PCA sampling, training
cfg.splitFractions = [0.70 0.15 0.15];  % train / validation / test
% Images are grouped by (class, scan): all fragments cut from the same scan
% of the same polymer always land in the same subset (no leakage).

%% ---------------- PCA band selection (Task 2) ----------------
cfg.numBands          = 10;    % number of ORIGINAL bands to keep
cfg.varianceThreshold = 95;    % PCs explaining this % of variance are used for ranking
cfg.pcaPixelsPerImage = 500;   % spectra sampled per TRAINING image (equal say per image)

%% ---------------- Padding (Task 3) ----------------
cfg.padMultiple = 8;   % target size is rounded UP to a multiple of this
                       % (the CNN halves the size 3 times -> 8 divides it evenly)
cfg.padValue    = 0;   % value used for padding AFTER z-score normalisation
                       % (0 == the training mean of every band, i.e. "neutral")

%% ---------------- CNN options (Task 5 baseline) ----------------
% Names follow the course example "deepldemo.m" (Lecture 8, example 3) so the
% options block looks familiar.  One struct = one complete CNN configuration.
cfg.hp.convFilterSizes = [3 3 3];    % filter size of each conv block (a scalar is reused for all)
cfg.hp.convNumFilters  = [16 32 64]; % filters per conv block; numel() = number of blocks (depth)
cfg.hp.poolSize        = 2;          % max-pool size
cfg.hp.stride          = 2;          % stride of the pooling
cfg.hp.useGlobalAvgPool = true;      % true: global average pooling before the head
                                     % false: flatten (as in deepldemo.m) straight into the FC layers
cfg.hp.fcLayerSize     = [];         % optional extra FC layer(s), e.g. 32 (ReLU added after each)
cfg.hp.useBatchNorm    = true;       % batch normalisation after every conv
cfg.hp.useDropout      = true;       % dropout before the final FC layer
cfg.hp.dropoutProb     = 0.3;
cfg.hp.l2              = 1e-4;       % L2 weight decay ('L2Regularization')
cfg.hp.optimizer       = 'adam';     % 'adam' | 'sgdm' | 'rmsprop'
cfg.hp.initLearnRate   = 1e-3;
cfg.hp.maxEpochs       = 60;
cfg.hp.miniBatchSize   = 16;
cfg.hp.validFrequency  = [];         % iterations between validations; [] = once per epoch
cfg.hp.shuffleMode     = 'every-epoch';   % 'once' | 'every-epoch' | 'never'
cfg.hp.validationPatience = Inf;     % early stopping patience (Inf = off)
cfg.hp.lrDropFactor    = 0.5;        % piecewise schedule: lr *= factor ...
cfg.hp.lrDropPeriod    = 20;         % ... every this many epochs
cfg.hp.augment         = true;       % random flips of training inputs (training only)
cfg.verboseLog         = true;       % console training log
cfg.plotsMode          = 'none';     % 'none' | 'training-progress' (live window)

%% ---------------- Experiments (Task 6) ----------------
cfg.expRepeats = 2;                % repeats (different init/shuffle seeds) per setting

%% ---------------- Hardware ----------------
cfg.executionEnvironment = 'auto'; % 'auto' | 'cpu' | 'gpu'

%% ---------------- Submission ----------------
cfg.submissionName = '2401ME57_ShreyasDas_project_2';   % -> <name>.zip
end