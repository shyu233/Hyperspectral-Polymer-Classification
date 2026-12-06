function fig = plotConfusionMatrix(C, classNames, titleStr, outPng)
%PLOTCONFUSIONMATRIX  Labelled heat-map: rows = TRUE class, columns = PREDICTED class.
%   Colour = row-normalised share (= recall), text = count (and %).
K = numel(classNames);
rowSum = sum(C, 2);  rowSum(rowSum == 0) = 1;
R = C ./ rowSum;
fig = figure('Position', [100 100 560 500]);
imagesc(R, [0 1]);  axis image;  colormap(parula(256));  colorbar;
set(gca, 'XTick', 1:K, 'XTickLabel', classNames, 'YTick', 1:K, 'YTickLabel', classNames, ...
         'FontSize', 11, 'TickLength', [0 0]);
xlabel('Predicted class');  ylabel('True class');  title(titleStr);
for i = 1:K
    for j = 1:K
        if R(i, j) < 0.5, col = 'w'; else, col = 'k'; end
        text(j, i, sprintf('%d\n(%.0f%%)', C(i, j), 100 * R(i, j)), ...
             'HorizontalAlignment', 'center', 'FontSize', 12, 'FontWeight', 'bold', 'Color', col);
    end
end
if nargin > 3, saveFigure(fig, outPng); end
end
