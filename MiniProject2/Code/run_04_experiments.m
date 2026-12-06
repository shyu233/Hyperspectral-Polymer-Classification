%% RUN_04_EXPERIMENTS  -- Task 6: controlled one-factor-at-a-time comparisons
%  Same split, same preprocessing, same seeds for every setting; only ONE
%  factor differs from the reference configuration (cfg.hp).  Each setting is
%  repeated cfg.expRepeats times with different seeds to see run-to-run noise.
%  Selection uses VALIDATION results only (test set untouched).
%  (An automatic grid / random / Bayesian search as in the lecture example 4
%   is provided separately in run_04b_hyperparameter_search.m.)
clc; close all;
cfg = config_project();
S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));  prep = S.prep;  T = S.T;
Ttr = T(T.Split == "train", :);
base = cfg.hp;
iterPerEpoch = ceil(height(Ttr) / base.miniBatchSize);

%% Define experiments: { factor, setting label, struct of changed option(s) }
E = { 'Reference',     'reference',                 struct()
      'Width',         'filters [8 16 32]',         struct('convNumFilters', [8 16 32])
      'Width',         'filters [32 64 128]',       struct('convNumFilters', [32 64 128])
      'Depth',         '2 blocks [16 32]',          struct('convNumFilters', [16 32])
      'Depth',         '4 blocks [16 32 64 128]',   struct('convNumFilters', [16 32 64 128])
      'Learning rate', 'lr 1e-2',                   struct('initLearnRate', 1e-2)
      'Learning rate', 'lr 1e-4',                   struct('initLearnRate', 1e-4)
      'Dropout',       'dropout off',               struct('useDropout', false)
      'Dropout',       'dropout 0.5',               struct('dropoutProb', 0.5)
      'L2',            'L2 0',                      struct('l2', 0)
      'L2',            'L2 1e-2',                   struct('l2', 1e-2)
      'Augmentation',  'no flips',                  struct('augment', false)
      'Head',          'flatten (no global pool)',  struct('useGlobalAvgPool', false) };
nE = size(E, 1);  R = cfg.expRepeats;
allNames = cellfun(@(a, b) sprintf('%s: %s', a, b), E(:,1), E(:,2), 'UniformOutput', false);

recs = cell(0, 1);  curves = cell(nE, R);
for e = 1:nE
    hp = applyChanges(base, E{e, 3});
    for r = 1:R
        seed = cfg.seed + 100 * r;
        fprintf('\n=== [%d/%d] %s | repeat %d (seed %d) ===\n', e, nE, allNames{e}, r, seed);
        [rec, ~, info] = evaluateConfig(hp, T, prep, cfg, seed);
        meta = struct('Experiment', allNames{e}, 'Factor', E{e,1}, 'Setting', E{e,2}, 'Repeat', r);
        fn = fieldnames(rec);
        for q = 1:numel(fn), meta.(fn{q}) = rec.(fn{q}); end
        recs{end+1, 1} = meta; %#ok<SAGROW>
        curves{e, r} = struct('TrainingLoss', info.TrainingLoss, 'ValidationLoss', info.ValidationLoss, ...
                              'TrainingAccuracy', info.TrainingAccuracy, 'ValidationAccuracy', info.ValidationAccuracy);
        fprintf('   train acc %.3f | val acc %.3f | val macro-F1 %.3f | val loss %.3f\n', ...
                rec.TrainAccuracy, rec.ValAccuracy, rec.ValMacroF1, rec.ValLoss);
    end
end
res = struct2table([recs{:}]');
writetable(res, fullfile(cfg.resultsDir, 'experiment_results_all_runs.csv'));

%% Summary: mean +/- std over repeats (kept in definition order)
[G, expNames] = findgroups(res.Experiment);
first = zeros(numel(expNames), 1);
for g = 1:numel(expNames), first(g) = find(strcmp(res.Experiment, expNames{g}), 1); end
[~, o] = sort(first);
vars = {'TrainAccuracy','TrainLoss','ValAccuracy','ValLoss','ValMacroPrecision', ...
        'ValMeanClassAccuracy','ValMacroF1','ValWeightedF1'};
Sm = table(expNames, 'VariableNames', {'Experiment'});
for v = 1:numel(vars)
    Sm.([vars{v} '_mean']) = splitapply(@mean, res.(vars{v}), G);
    Sm.([vars{v} '_std'])  = splitapply(@std,  res.(vars{v}), G);
end
Sm.NumLearnables = splitapply(@max, res.NumLearnables, G);
Sm = Sm(o, :);
writetable(Sm, fullfile(cfg.resultsDir, 'experiment_results_summary.csv'));
disp(Sm(:, {'Experiment','TrainAccuracy_mean','ValAccuracy_mean','ValMacroF1_mean','ValMacroF1_std','ValLoss_mean'}));

%% Best configuration by mean validation macro-F1 (ties -> lower validation loss)
[~, ord] = sortrows([-Sm.ValMacroF1_mean, Sm.ValLoss_mean]);
bestName = Sm.Experiment{ord(1)};
bestE  = find(strcmp(allNames, bestName));
bestHp = applyChanges(base, E{bestE, 3});
fprintf('\nBest configuration on validation data: %s\n', bestName);

%% Plots
% (a) validation accuracy and macro-F1 with error bars
fig = figure('Position', [100 100 1100 480]);
x = 1:height(Sm);
bar(x, [Sm.ValAccuracy_mean Sm.ValMacroF1_mean]); hold on;
errorbar(x - 0.14, Sm.ValAccuracy_mean, Sm.ValAccuracy_std, 'k.', 'HandleVisibility', 'off');
errorbar(x + 0.14, Sm.ValMacroF1_mean,  Sm.ValMacroF1_std,  'k.', 'HandleVisibility', 'off');
set(gca, 'XTick', x, 'XTickLabel', strrep(Sm.Experiment, ': ', newline), 'FontSize', 8);
xtickangle(35); ylim([0 1.08]); grid on; ylabel('Validation score (mean \pm std over repeats)');
legend({'Overall accuracy', 'Macro F1'}, 'Location', 'southoutside', 'Orientation', 'horizontal');
title('Controlled experiments: validation performance');
saveFigure(fig, fullfile(cfg.plotsDir, 'experiment_comparison_validation.png'));

% (b) train vs validation loss per factor (repeat 1; reference included)
factors = unique(E(2:end, 1), 'stable');
for f = 1:numel(factors)
    fig = figure('Position', [100 100 950 380]);
    members = [1; find(strcmp(E(:,1), factors{f}))];
    cmap = lines(numel(members));
    for pass = 1:2
        subplot(1, 2, pass);  hold on;
        for q = 1:numel(members)
            c = curves{members(q), 1};
            if pass == 1
                y = smoothdata(c.TrainingLoss, 'movmean', iterPerEpoch);  xx = (1:numel(y)) / iterPerEpoch;
            else
                y = c.ValidationLoss;  ok = ~isnan(y);  xx = find(ok) / iterPerEpoch;  y = y(ok);
            end
            plot(xx, y, 'LineWidth', 1.5, 'Color', cmap(q, :));
        end
        grid on; xlabel('Epoch'); ylabel('Loss'); set(gca, 'YScale', 'log');
        if pass == 1, title('Training loss (smoothed)'); else, title('Validation loss'); end
        if pass == 2, legend(E(members, 2), 'Location', 'northeast', 'FontSize', 8); end
    end
    sgtitle(sprintf('Factor: %s', factors{f}));
    saveFigure(fig, fullfile(cfg.plotsDir, ['experiment_curves_' lower(regexprep(factors{f}, '\W+', '_')) '.png']));
end

%% Save + metric definitions
save(fullfile(cfg.resultsDir, 'experiment_results.mat'), 'res', 'Sm', 'curves', 'E', 'bestHp', 'bestName', 'cfg');
save(fullfile(cfg.resultsDir, 'best_config.mat'), 'bestHp', 'bestName');
writeMetricDefinitions(fullfile(cfg.resultsDir, 'metric_definitions.txt'));
fprintf('Task 6 done. Results in %s\n', cfg.resultsDir);
