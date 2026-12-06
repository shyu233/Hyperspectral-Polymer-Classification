%% RUN_03_CHECK_DATASTORES  -- Task 4: build and verify the datastores
clc; close all;
cfg = config_project();
S = load(fullfile(cfg.modelDir, 'preprocessing_settings.mat'));  prep = S.prep;  T = S.T;
expectedSize = [prep.targetSize numel(prep.bandIdx)];

names = {'train', 'val', 'test'};
for s = 1:3
    Ts = T(T.Split == names{s}, :);
    ds = makeDatastore(Ts.File, Ts.Class, prep, false);

    % read every observation: fixed size, categorical label, label order matches table
    labelsRead = strings(0, 1);
    reset(ds);
    while hasdata(ds)
        d = read(ds);
        assert(isequal(size(d{1}), expectedSize), 'Wrong tensor size in %s datastore', names{s});
        assert(iscategorical(d{2}), 'Label is not categorical');
        labelsRead(end+1, 1) = string(d{2}); %#ok<SAGROW>
    end
    assert(isequal(labelsRead, string(Ts.Class)), 'Labels/files out of order');
    fprintf('\n%-5s datastore: %d observations, every tensor %s, labels verified.\n', ...
            names{s}, height(Ts), mat2str(expectedSize));
    disp(array2table(countcats(Ts.Class)', 'VariableNames', cfg.classNames, 'RowNames', {'count'}));
end

% show example network inputs (channel 1 after normalisation + padding)
Ts = T(T.Split == "train", :);
fig = figure('Position', [100 100 1000 300]);
for k = 1:4
    i = find(Ts.Class == cfg.classNames{k}, 1);
    X = readSample(char(Ts.File(i)), prep);
    subplot(1, 4, k);  imagesc(X(:, :, 1));  axis image off;  colorbar;
    title(sprintf('%s: input channel 1\n(%dx%d original, zero padding visible)', ...
          cfg.classNames{k}, Ts.Height(i), Ts.Width(i)), 'FontSize', 9);
end
sgtitle('Example datastore outputs (what the CNN actually receives)');
saveFigure(fig, fullfile(cfg.plotsDir, 'datastore_example_inputs.png'));
fprintf('\nTask 4 checks passed.\n');
