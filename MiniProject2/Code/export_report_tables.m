%% EXPORT_REPORT_TABLES  -- writes Report/generated_tables.tex from the result files
%  The LaTeX report (Report/report.tex) \input{}s this file, so tables always
%  match the numbers produced by the code.
clear; clc;
cfg = config_project();
f = fopen(fullfile(cfg.reportDir, 'generated_tables.tex'), 'w');

% ---- experiments summary ----
Sm = readtable(fullfile(cfg.resultsDir, 'experiment_results_summary.csv'));
fprintf(f, '%% Controlled experiments (mean $\\pm$ std over repeats)\n');
fprintf(f, '\\newcommand{\\experimentsTable}{\\begin{tabular}{lrrrrr}\n\\toprule\n');
fprintf(f, 'Setting & Train acc. & Val acc. & Val macro-F1 & Val loss & Params \\\\\n\\midrule\n');
for i = 1:height(Sm)
    fprintf(f, '%s & %.3f & %.3f $\\pm$ %.3f & %.3f $\\pm$ %.3f & %.3f & %d \\\\\n', ...
        texEsc(Sm.Experiment{i}), Sm.TrainAccuracy_mean(i), Sm.ValAccuracy_mean(i), Sm.ValAccuracy_std(i), ...
        Sm.ValMacroF1_mean(i), Sm.ValMacroF1_std(i), Sm.ValLoss_mean(i), Sm.NumLearnables(i));
end
fprintf(f, '\\bottomrule\n\\end{tabular}}\n\n');

% ---- class-wise test metrics ----
W = load(fullfile(cfg.resultsDir, 'final_test_metrics.mat'));  m = W.m;
fprintf(f, '\\newcommand{\\classwiseTable}{\\begin{tabular}{lrrrr}\n\\toprule\n');
fprintf(f, 'Class & Support & Precision & Recall & F1 \\\\\n\\midrule\n');
for k = 1:numel(m.classNames)
    fprintf(f, '%s & %d & %.3f & %.3f & %.3f \\\\\n', m.classNames{k}, m.support(k), m.precision(k), m.recall(k), m.f1(k));
end
fprintf(f, '\\midrule\nMacro avg. & %d & %.3f & %.3f & %.3f \\\\\n', sum(m.support), m.macroPrecision, m.macroRecall, m.macroF1);
fprintf(f, 'Weighted F1 & & & & %.3f \\\\\nOverall accuracy & & & & %.3f \\\\\n', m.weightedF1, m.accuracy);
fprintf(f, '\\bottomrule\n\\end{tabular}}\n\n');

% ---- confusion matrix ----
fprintf(f, '\\newcommand{\\confusionTable}{\\begin{tabular}{l|%s}\n', repmat('r', 1, numel(m.classNames)));
fprintf(f, ' & %s \\\\\n\\hline\n', strjoin(strcat('pred.~', m.classNames), ' & '));
for k = 1:numel(m.classNames)
    fprintf(f, 'true %s & %s \\\\\n', m.classNames{k}, strjoin(arrayfun(@num2str, m.confusion(k, :), 'UniformOutput', false), ' & '));
end
fprintf(f, '\\end{tabular}}\n');
fclose(f);
fprintf('Wrote %s\n', fullfile(cfg.reportDir, 'generated_tables.tex'));

function s = texEsc(s)
s = strrep(s, '_', '\_');  s = strrep(s, '%', '\%');  s = strrep(s, '&', '\&');
end
