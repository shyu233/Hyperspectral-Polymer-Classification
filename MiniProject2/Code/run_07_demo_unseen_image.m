%% RUN_07_DEMO_UNSEEN_IMAGE  -- Task 8 demonstration
%  By default the unseen image is the first TEST-split image (never used for
%  training, band selection, normalisation or model selection).
%  To use another image, set  unseenBil = 'C:\path\to\image.bil';  below.
clc; close all;
cfg = config_project();
unseenBil = '';                                    % <-- optional manual path

S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));  T = S.T;
if isempty(unseenBil)
    Tte = T(T.Split == "test", :);
    unseenBil = char(Tte.File(1));
    trueClass = char(Tte.Class(1));
    src = sprintf('Held-out TEST image %s (true class from folder: %s)', unseenBil, trueClass);
else
    src = sprintf('User-supplied image %s', unseenBil);
end
fprintf('Source of unseen image: %s\n', src);

result = classify_unseen_image(unseenBil);

fid = fopen(fullfile(cfg.resultsDir, 'unseen_image_source.txt'), 'w');
fprintf(fid, 'Source: %s\nPredicted: %s\nStatus: %s\n', src, result.predictedClass, result.status);
fclose(fid);
