function fig = plotPCA(sel, outPng)
%PLOTPCA  PCA explained variance and per-band importance (selected bands marked).
fig = figure('Position', [100 100 980 400]);
nShow = min(15, numel(sel.explained));
subplot(1, 2, 1);
yyaxis left;  bar(1:nShow, sel.explained(1:nShow));  ylabel('Explained variance (%)');
yyaxis right; plot(1:nShow, cumsum(sel.explained(1:nShow)), 'o-', 'LineWidth', 1.4);
hold on; yline(sel.varianceThreshold, '--k');  ylabel('Cumulative (%)'); ylim([0 105]);
xlabel('Principal component'); grid on;
title(sprintf('PCA of training spectra (%d PCs reach %g%%)', sel.numPCsUsed, sel.varianceThreshold));
subplot(1, 2, 2);
plot(sel.wavelength, sel.importance, 'Color', [0.5 0.5 0.5]); hold on;
plot(sel.selectedWavelength, sel.importance(sel.bandIdx), 'rv', 'MarkerFaceColor', 'r');
grid on; xlabel('Wavelength (nm)'); ylabel('Importance (variance-weighted squared loading)');
title('Band importance; red = 10 selected bands');
legend({'all 168 bands', 'selected'}, 'Location', 'north');
if nargin > 1, saveFigure(fig, outPng); end
end
