%% RUN_04B_HYPERPARAMETER_SEARCH  -- OPTIONAL automatic tuning (lecture example 4 style)
%  Lecture 8 / example 4 showed three ways to tune hyper-parameters on a
%  validation set: grid search, random search and Bayesian optimisation.
%  This script applies the same three ideas to the CNN.  Choose the method
%  below.  Selection uses VALIDATION results only; the test set stays untouched.
%  Difference to the lecture code: models are scored on a fixed, grouped
%  validation split (no leakage), and the winner is NOT evaluated on the test
%  set here - that happens once, in run_06_evaluate_final.
clc; close all;
cfg = config_project();

%% ================= USER-ADJUSTABLE OPTIONS =================
searchMode = 'grid';     % 'grid' | 'random' | 'bayesopt'
numTrials  = 12;         % random search trials / bayesopt evaluations
saveAsBest = false;      % true: winner overwrites Results/best_config.mat (used by run_05)

% grid-search space (grid size = product of the lengths = 2 x 2 x 3 = 12 trainings)
lrGrid      = [1e-2 1e-3];
dropGrid    = [0 0.5];                       % 0 = dropout switched off
filterGrid  = {[8 16 32], [16 32 64], [32 64 128]};

% random-search space
rndLR       = [1e-4 1e-2];                   % sampled log-uniformly
rndDropout  = [0 0.2 0.3 0.5];
rndFilters  = {[8 16 32], [16 32 64], [32 64 128], [16 32]};
rndBatch    = [8 16 32];
rndL2       = [0 1e-4 1e-3];
%% ===========================================================

S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));  prep = S.prep;  T = S.T;
base = cfg.hp;
recs = cell(0, 1);

switch searchMode
    case 'grid'
        trials = {};
        for lr = lrGrid
            for dp = dropGrid
                for fi = 1:numel(filterGrid)
                    trials{end+1} = makeHp(base, lr, dp, filterGrid{fi}, base.miniBatchSize, base.l2); %#ok<SAGROW>
                end
            end
        end
    case 'random'
        rng(cfg.seed, 'twister');
        trials = cell(1, numTrials);
        for i = 1:numTrials
            lr = 10 ^ (log10(rndLR(1)) + rand * (log10(rndLR(2)) - log10(rndLR(1))));
            trials{i} = makeHp(base, lr, rndDropout(randi(numel(rndDropout))), ...
                               rndFilters{randi(numel(rndFilters))}, rndBatch(randi(numel(rndBatch))), ...
                               rndL2(randi(numel(rndL2))));
        end
    case 'bayesopt'
        trials = {};
    otherwise
        error('searchMode must be grid, random or bayesopt');
end

if strcmp(searchMode, 'bayesopt')
    store = containers.Map('KeyType', 'double', 'ValueType', 'any');   % handle object: collects every trial
    optimVars = [
        optimizableVariable('learningRate', [1e-4 1e-2], 'Transform', 'log')
        optimizableVariable('dropout',      [0 0.6])
        optimizableVariable('widthBase',    [4 32], 'Type', 'integer')   % filters = [w 2w 4w]
        optimizableVariable('l2',           [1e-6 1e-2], 'Transform', 'log')];
    objFcn = @(params) bayesObjective(params, T, prep, cfg, base, store);
    bayesopt(objFcn, optimVars, 'MaxObjectiveEvaluations', numTrials, ...
             'AcquisitionFunctionName', 'expected-improvement-plus', 'Verbose', 1, 'PlotFcn', []);
    for k = 1:store.Count, recs{end+1, 1} = store(k); end %#ok<SAGROW>
else
    for i = 1:numel(trials)
        fprintf('\n=== %s search: trial %d/%d ===\n', searchMode, i, numel(trials));
        [rec, ~, ~] = evaluateConfig(trials{i}, T, prep, cfg, cfg.seed);
        recs{end+1, 1} = trialRecord(i, trials{i}, rec); %#ok<SAGROW>
        fprintf('   val acc %.3f | val macro-F1 %.3f | val loss %.3f\n', rec.ValAccuracy, rec.ValMacroF1, rec.ValLoss);
    end
end

%% Rank: highest validation macro-F1, ties -> lowest validation loss
Tr = struct2table([recs{:}]');
[~, ord] = sortrows([-Tr.ValMacroF1, Tr.ValLoss]);
Tr = Tr(ord, :);
disp(Tr(:, {'Trial','LearningRate','Dropout','Filters','BatchSize','L2','ValAccuracy','ValMacroF1','ValLoss'}));
writetable(Tr, fullfile(cfg.resultsDir, ['hyperparameter_search_' searchMode '.csv']));

best = Tr(1, :);
fprintf('\nBest trial (%s search): lr %.3g, dropout %.2g, filters %s, batch %d, L2 %.2g -> val macro-F1 %.3f, val loss %.3f\n', ...
        searchMode, best.LearningRate, best.Dropout, best.Filters{1}, best.BatchSize, best.L2, best.ValMacroF1, best.ValLoss);
bestHp = makeHp(base, best.LearningRate, best.Dropout, str2num(best.Filters{1}), best.BatchSize, best.L2); %#ok<ST2NM>
bestName = sprintf('%s search best: %s', searchMode, best.Filters{1});

%% Plot: score of every trial in the order tried
Tt = sortrows(Tr, 'Trial');
fig = figure('Position', [100 100 760 380]);
yyaxis left;  plot(Tt.Trial, Tt.ValMacroF1, 'o-', 'LineWidth', 1.3);  ylabel('Validation macro-F1');  ylim([0 1.05]);
yyaxis right; plot(Tt.Trial, Tt.ValLoss, 's--', 'LineWidth', 1.3);   ylabel('Validation loss');
grid on; xlabel('Trial'); title(sprintf('Hyper-parameter search (%s)', searchMode));
saveFigure(fig, fullfile(cfg.plotsDir, ['hyperparameter_search_' searchMode '.png']));

save(fullfile(cfg.resultsDir, ['hyperparameter_search_' searchMode '.mat']), 'Tr', 'bestHp', 'bestName', 'searchMode');
if saveAsBest
    save(fullfile(cfg.resultsDir, 'best_config.mat'), 'bestHp', 'bestName');
    fprintf('best_config.mat overwritten: run_05_train_final_cnn will use this configuration.\n');
end

%% ---------------- local functions ----------------
function hp = makeHp(base, lr, drop, filters, bs, l2)
hp = base;
hp.initLearnRate = lr;  hp.convNumFilters = filters;  hp.miniBatchSize = bs;  hp.l2 = l2;
if drop > 0, hp.useDropout = true;  hp.dropoutProb = drop;  else, hp.useDropout = false; end
end

function r = trialRecord(i, hp, rec)
drop = 0;  if hp.useDropout, drop = hp.dropoutProb; end
r = struct('Trial', i, 'LearningRate', hp.initLearnRate, 'Dropout', drop, ...
           'Filters', {mat2str(hp.convNumFilters)}, 'BatchSize', hp.miniBatchSize, 'L2', hp.l2);
fn = fieldnames(rec);
for q = 1:numel(fn), r.(fn{q}) = rec.(fn{q}); end
end

function err = bayesObjective(params, T, prep, cfg, base, store)
w  = params.widthBase;
hp = makeHp(base, params.learningRate, params.dropout, [w 2*w 4*w], base.miniBatchSize, params.l2);
rec = evaluateConfig(hp, T, prep, cfg, cfg.seed);
k = store.Count + 1;
store(k) = trialRecord(k, hp, rec);
err = rec.ValLoss;   % smooth objective: accuracy saturates at 100 % on only 30 validation images
end
