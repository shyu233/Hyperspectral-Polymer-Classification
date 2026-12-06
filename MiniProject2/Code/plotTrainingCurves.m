function fig = plotTrainingCurves(info, iterPerEpoch, titleStr, outPng)
%PLOTTRAININGCURVES  Loss and accuracy of training vs validation against epochs.
%   Training values are per mini-batch (noisy, with augmentation + dropout on);
%   validation values are measured once per epoch on the untouched val set.
it = (1:numel(info.TrainingLoss)) / iterPerEpoch;
vIdx = find(~isnan(info.ValidationLoss));
fig = figure('Position', [100 100 900 380]);
subplot(1, 2, 1);
plot(it, info.TrainingLoss, 'Color', [0.7 0.8 1]); hold on;
plot(it, smoothdata(info.TrainingLoss, 'movmean', iterPerEpoch), 'b', 'LineWidth', 1.5);
plot(it(vIdx), info.ValidationLoss(vIdx), 'r-o', 'LineWidth', 1.2, 'MarkerSize', 3);
grid on; xlabel('Epoch'); ylabel('Loss (cross-entropy)'); title('Loss');
legend({'train (mini-batch)', 'train (smoothed)', 'validation'}, 'Location', 'northeast');
subplot(1, 2, 2);
plot(it, info.TrainingAccuracy, 'Color', [0.7 0.8 1]); hold on;
plot(it, smoothdata(info.TrainingAccuracy, 'movmean', iterPerEpoch), 'b', 'LineWidth', 1.5);
plot(it(vIdx), info.ValidationAccuracy(vIdx), 'r-o', 'LineWidth', 1.2, 'MarkerSize', 3);
grid on; xlabel('Epoch'); ylabel('Accuracy (%)'); title('Accuracy'); ylim([0 105]);
sgtitle(titleStr);
if nargin > 3, saveFigure(fig, outPng); end
end
