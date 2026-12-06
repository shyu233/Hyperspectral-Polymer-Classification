function [rec, net, info] = evaluateConfig(hp, T, prep, cfg, seed)
%EVALUATECONFIG  Train one configuration and score it on TRAIN and VALIDATION data.
%   Used by run_04_experiments (controlled comparisons) and
%   run_04b_hyperparameter_search (grid / random / Bayesian search).
%   Both training and validation scores are computed WITHOUT augmentation
%   after training.  The TEST split is never used.
Ttr = T(T.Split == "train", :);
Tva = T(T.Split == "val", :);
[net, info, secs] = trainOneConfig(hp, T, prep, cfg, seed);
[pTr, sTr] = predictFiles(net, Ttr.File, prep);   mTr = computeMetrics(Ttr.Class, pTr, cfg.classNames, sTr);
[pVa, sVa] = predictFiles(net, Tva.File, prep);   mVa = computeMetrics(Tva.Class, pVa, cfg.classNames, sVa);
rec = struct('Seed', seed, ...
    'TrainAccuracy', mTr.accuracy, 'TrainLoss', mTr.loss, ...
    'ValAccuracy', mVa.accuracy, 'ValLoss', mVa.loss, ...
    'ValMacroPrecision', mVa.macroPrecision, 'ValMeanClassAccuracy', mVa.meanClassAccuracy, ...
    'ValMacroF1', mVa.macroF1, 'ValWeightedF1', mVa.weightedF1, ...
    'TrainSeconds', secs, 'NumLearnables', countLearnables(net));
end
