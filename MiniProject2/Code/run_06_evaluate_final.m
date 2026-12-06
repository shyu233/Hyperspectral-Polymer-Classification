%% RUN_06_EVALUATE_FINAL  -- Task 7: evaluate the final CNN on the held-out TEST images
clc; close all;
cfg = config_project();
M = load(fullfile(cfg.modelDir, 'trained_cnn.mat'));
S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));
net = M.net;  prep = S.prep;  T = S.T;
assert(isequal(cellstr(net.Layers(end).Classes)', cfg.classNames), 'Class order mismatch');

Tte = T(T.Split == "test", :);
[pred, scores] = predictFiles(net, Tte.File, prep);
m = computeMetrics(Tte.Class, pred, cfg.classNames, scores);

%% Console report
fprintf('\n===== TEST SET (%d held-out images) =====\n', height(Tte));
fprintf('Overall accuracy : %.4f\n', m.accuracy);
fprintf('Macro  precision / recall / F1 : %.4f / %.4f / %.4f\n', m.macroPrecision, m.macroRecall, m.macroF1);
fprintf('Weighted F1      : %.4f   | mean class-wise accuracy (macro recall): %.4f\n', m.weightedF1, m.meanClassAccuracy);
disp(array2table(m.confusion, 'VariableNames', strcat('pred_', cfg.classNames), 'RowNames', strcat('true_', cfg.classNames)));
disp(m.classwise);

%% Plots
plotConfusionMatrix(m.confusion, cfg.classNames, sprintf('Test confusion matrix (accuracy %.1f%%)', 100*m.accuracy), ...
                    fullfile(cfg.plotsDir, 'confusion_matrix_test.png'));
plotClasswiseMetrics(m, 'Class-wise test metrics', fullfile(cfg.plotsDir, 'classwise_metrics_test.png'));

%% Tables
P = table(Tte.File, Tte.Class, pred, 'VariableNames', {'File', 'TrueClass', 'PredictedClass'});
for k = 1:numel(cfg.classNames), P.(['score_' cfg.classNames{k}]) = scores(:, k); end
P.Correct = P.TrueClass == P.PredictedClass;
writetable(P, fullfile(cfg.resultsDir, 'test_predictions.csv'));
writetable(m.classwise, fullfile(cfg.resultsDir, 'test_classwise_metrics.csv'));

% overall results of the final model for all three subsets
Ttr = T(T.Split == "train", :);  Tva = T(T.Split == "val", :);
[p1, s1] = predictFiles(net, Ttr.File, prep);  m1 = computeMetrics(Ttr.Class, p1, cfg.classNames, s1);
[p2, s2] = predictFiles(net, Tva.File, prep);  m2 = computeMetrics(Tva.Class, p2, cfg.classNames, s2);
ms = {m1, m2, m}; nm = {'train', 'val', 'test'};
rowsF = cell(3, 1);
for i = 1:3
    rowsF{i} = table(string(nm{i}), sum(ms{i}.support), ms{i}.accuracy, ms{i}.macroPrecision, ms{i}.macroRecall, ...
         ms{i}.macroF1, ms{i}.weightedF1, ms{i}.meanClassAccuracy, ms{i}.loss, ...
         'VariableNames', {'Subset','Images','Accuracy','MacroPrecision','MacroRecall','MacroF1', ...
                           'WeightedF1','MeanClassAccuracy','Loss'});
end
F = vertcat(rowsF{:});
writetable(F, fullfile(cfg.resultsDir, 'final_model_results.csv'));
save(fullfile(cfg.resultsDir, 'final_test_metrics.mat'), 'm', 'P', 'F');

%% Auto-generated facts for the five required evaluation questions
C = m.confusion;  K = numel(cfg.classNames);
off = C;  off(1:K+1:end) = 0;
[vals, order] = sort(off(:), 'descend');
L = {};
[~, iP] = max(m.precision);  [~, iR] = max(m.recall);
L{end+1} = sprintf('Q1  Highest precision: %s; highest recall: %s (ties: precision %s | recall %s)', ...
    cfg.classNames{iP}, cfg.classNames{iR}, ...
    strjoin(cfg.classNames(m.precision == max(m.precision)), ','), strjoin(cfg.classNames(m.recall == max(m.recall)), ','));
if vals(1) == 0
    L{end+1} = 'Q2  No confusions on the test set (every off-diagonal entry is 0).';
else
    for q = 1:min(3, nnz(vals))
        [r, c] = ind2sub([K K], order(q));
        L{end+1} = sprintf('Q2  #%d confusion: true %s predicted as %s, %d image(s)', q, cfg.classNames{r}, cfg.classNames{c}, vals(q)); %#ok<AGROW>
    end
end
L{end+1} = sprintf('Q3  Overall accuracy %.3f while the lowest class recall is %.3f (%s)', ...
    m.accuracy, min(m.recall), cfg.classNames{find(m.recall == min(m.recall), 1)});
L{end+1} = sprintf('Q4  Macro F1 %.3f vs accuracy %.3f vs weighted F1 %.3f (classes in test: %s)', ...
    m.macroF1, m.accuracy, m.weightedF1, mat2str(m.support'));
L{end+1} = sprintf('Q5  Undefined precision flags: %s ; undefined recall flags: %s', mat2str(m.undefinedPrecision'), mat2str(m.undefinedRecall'));
fid = fopen(fullfile(cfg.resultsDir, 'evaluation_summary.txt'), 'w');  fprintf(fid, '%s\n', L{:});  fclose(fid);
fprintf('\n%s\n', strjoin(L, newline));

%% Representative errors
bad = find(~P.Correct);
if isempty(bad)
    fprintf('\nNo misclassified test images - nothing to display. (Document this honestly in the report.)\n');
else
    n = min(numel(bad), 8);
    fig = figure('Position', [100 100 220*n 260]);
    for q = 1:n
        i = bad(q);
        subplot(1, n, q);  imshow(pseudoRGB(readBilCube(P.File(i))));
        [~, nmx] = fileparts(char(P.File(i)));
        title(sprintf('%s\ntrue %s\npred %s (p=%.2f)', strrep(nmx, '_', '\_'), char(P.TrueClass(i)), ...
              char(P.PredictedClass(i)), max(scores(i, :))), 'FontSize', 8);
    end
    saveFigure(fig, fullfile(cfg.plotsDir, 'misclassified_examples.png'));
end
