%% MAKE_SUBMISSION_ZIP  -- builds <Rollnumber_name>_project_2.zip (max 25 MB)
%  Includes Code/, Model/, Results/ (incl. Plots/), Report/ and README.
%  Excludes the dataset, temp/backup files and any other copies.
%  Run it AFTER run_all and after putting the final report PDF in Report/.
clear; clc;
cfg = config_project();
stage = fullfile(tempdir, cfg.submissionName);
if isfolder(stage), rmdir(stage, 's'); end
mkdir(stage);

items = {'Code', 'Model', 'Results', 'Report'};
for i = 1:numel(items)
    src = fullfile(cfg.projectRoot, items{i});
    if ~isfolder(src), error('Missing folder %s', src); end
    copyfile(src, fullfile(stage, items{i}));
end
for f = {'README.md', 'README.txt'}
    if isfile(fullfile(cfg.projectRoot, f{1})), copyfile(fullfile(cfg.projectRoot, f{1}), stage); end
end

% remove clutter
junk = [dir(fullfile(stage, '**', '*.asv')); dir(fullfile(stage, '**', '*~')); ...
        dir(fullfile(stage, '**', '.DS_Store')); dir(fullfile(stage, '**', '*.aux')); ...
        dir(fullfile(stage, '**', '*.log')); dir(fullfile(stage, '**', '*.out')); ...
        dir(fullfile(stage, '**', '*.bil')); dir(fullfile(stage, '**', '*.hdr'))];
for i = 1:numel(junk), delete(fullfile(junk(i).folder, junk(i).name)); end

% required items present?
req = {'Model/trained_cnn.mat', 'Model/preprocessing_settings.mat', 'Code/classify_unseen_image.m', ...
       'Results/Plots/confusion_matrix_test.png', 'Results/Plots/pca_explained_variance.png'};
for i = 1:numel(req)
    if ~isfile(fullfile(stage, req{i})), warning('Required file missing: %s', req{i}); end
end
if isempty(dir(fullfile(stage, 'Report', '*.pdf'))), warning('No report PDF found in Report/.'); end

zipFile = fullfile(cfg.projectRoot, [cfg.submissionName '.zip']);
if isfile(zipFile), delete(zipFile); end
zip(zipFile, cfg.submissionName, tempdir);
d = dir(zipFile);
fprintf('Created %s (%.2f MB)\n', zipFile, d.bytes / 1e6);
if d.bytes > 25e6, warning('ZIP is larger than 25 MB!'); end
rmdir(stage, 's');
