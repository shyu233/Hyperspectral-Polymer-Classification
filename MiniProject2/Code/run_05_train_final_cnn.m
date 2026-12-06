%% RUN_05_TRAIN_FINAL_CNN  -- Task 5: train the final CNN and save everything needed
%  Uses the configuration that won on VALIDATION data in run_04_experiments
%  (falls back to cfg.hp if the experiments have not been run).
%  The test split is NOT used here.
clc; close all;
cfg = config_project();
S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));  prep = S.prep;  T = S.T;
Ttr = T(T.Split == "train", :);   Tva = T(T.Split == "val", :);

hp = cfg.hp;
bestFile = fullfile(cfg.resultsDir, 'best_config.mat');
if isfile(bestFile)
    B = load(bestFile);  hp = B.bestHp;
    fprintf('Using configuration selected on validation data: %s\n', B.bestName);
else
    warning('No best_config.mat found (run_04_experiments not run); using the reference cfg.hp.');
end
disp(hp);

[net, trainInfo, secs] = trainOneConfig(hp, T, prep, cfg, cfg.seed);
fprintf('Training finished in %.1f s\n', secs);

%% Validation / training performance of the final network
[pTr, sTr] = predictFiles(net, Ttr.File, prep);   mTr = computeMetrics(Ttr.Class, pTr, cfg.classNames, sTr);
[pVa, sVa] = predictFiles(net, Tva.File, prep);   mVa = computeMetrics(Tva.Class, pVa, cfg.classNames, sVa);
fprintf('Train: accuracy %.3f  loss %.3f | Validation: accuracy %.3f  macro-F1 %.3f  loss %.3f\n', ...
        mTr.accuracy, mTr.loss, mVa.accuracy, mVa.macroF1, mVa.loss);

iterPerEpoch = ceil(height(Ttr) / hp.miniBatchSize);
plotTrainingCurves(trainInfo, iterPerEpoch, 'Final CNN: training vs validation', ...
                   fullfile(cfg.plotsDir, 'training_curves_final_model.png'));

%% Save the model together with every preprocessing parameter it needs
classNames = cellstr(net.Layers(end).Classes)';
bandIdx    = prep.bandIdx;     targetSize = prep.targetSize;
mu         = prep.mu;          sigma      = prep.sigma;     padValue = prep.padValue;
trainDate  = datestr(now); %#ok<TNOW1,DATST>
save(fullfile(cfg.modelDir, 'trained_cnn.mat'), 'net', 'hp', 'classNames', 'bandIdx', ...
     'targetSize', 'mu', 'sigma', 'padValue', 'prep', 'trainInfo', 'trainDate');
fprintf('Saved Model/trained_cnn.mat (class order: %s)\n', strjoin(classNames, ', '));
