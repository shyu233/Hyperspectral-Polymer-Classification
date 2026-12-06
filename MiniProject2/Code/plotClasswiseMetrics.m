function fig = plotClasswiseMetrics(m, titleStr, outPng)
%PLOTCLASSWISEMETRICS  Grouped bars of precision / recall / F1 per class.
fig = figure('Position', [100 100 640 420]);
b = bar([m.precision m.recall m.f1], 'grouped');
set(gca, 'XTickLabel', m.classNames, 'FontSize', 11);  ylim([0 1.05]);  grid on;
ylabel('Score');  title(titleStr);
legend({'Precision', 'Recall', 'F1'}, 'Location', 'southoutside', 'Orientation', 'horizontal');
for s = 1:numel(b)
    xt = b(s).XEndPoints;  yt = b(s).YEndPoints;
    for i = 1:numel(xt)
        text(xt(i), yt(i) + 0.015, sprintf('%.2f', yt(i)), 'HorizontalAlignment', 'center', 'FontSize', 8);
    end
end
if nargin > 2, saveFigure(fig, outPng); end
end
