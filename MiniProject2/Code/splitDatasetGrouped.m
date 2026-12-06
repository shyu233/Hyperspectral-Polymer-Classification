function T = splitDatasetGrouped(T, cfg)
%SPLITDATASETGROUPED  Stratified, leakage-free 70/15/15 split (train/val/test).
%   * Stratified : done separately inside every class.
%   * Grouped    : whole groups (class+scan) are assigned, never single images,
%                  so fragments of one scan cannot sit in two subsets.
%   * Seeded     : rng(cfg.seed) -> identical split on every run.
%   With 10 scans per class: 7 train, and the remaining 3 are divided 2/1 or
%   1/2 (alternating between classes) so that val and test both end up with
%   15 % of the images overall.

rng(cfg.seed, 'twister');
fr = cfg.splitFractions(:)' / sum(cfg.splitFractions);
Split = strings(height(T), 1);

for k = 1:numel(cfg.classNames)
    inClass = T.Class == cfg.classNames{k};
    groups  = unique(T.GroupKey(inClass));
    nG      = numel(groups);
    groups  = groups(randperm(nG));              % seeded shuffle of the groups

    nTrain = round(fr(1) * nG);
    nRest  = nG - nTrain;
    x      = nRest * fr(2) / (fr(2) + fr(3));    % ideal number of val groups
    if mod(k, 2) == 1, nVal = ceil(x); else, nVal = floor(x); end
    nVal   = min(max(nVal, 1), nRest - 1);       % >=1 group each for val and test

    trainG = groups(1:nTrain);
    valG   = groups(nTrain+1 : nTrain+nVal);
    testG  = groups(nTrain+nVal+1 : end);

    Split(inClass & ismember(T.GroupKey, trainG)) = "train";
    Split(inClass & ismember(T.GroupKey, valG))   = "val";
    Split(inClass & ismember(T.GroupKey, testG))  = "test";
end
T.Split = categorical(Split, {'train', 'val', 'test'});

% ---- leakage check: every group lives in exactly one subset ----
ug = unique(T.GroupKey);
for i = 1:numel(ug)
    s = unique(T.Split(T.GroupKey == ug(i)));
    assert(numel(s) == 1, 'Leakage: group %s appears in several subsets', ug(i));
end

% ---- report ----
cnt = accumarray([double(T.Class) double(T.Split)], 1, [numel(cfg.classNames) 3]);
fprintf('\nImages per class and subset (grouped, stratified split, seed %d):\n', cfg.seed);
disp(array2table(cnt, 'VariableNames', {'train','val','test'}, 'RowNames', cfg.classNames));
fprintf('Totals: train %d (%.1f%%), val %d (%.1f%%), test %d (%.1f%%)\n', ...
    sum(cnt(:,1)), 100*sum(cnt(:,1))/sum(cnt(:)), ...
    sum(cnt(:,2)), 100*sum(cnt(:,2))/sum(cnt(:)), ...
    sum(cnt(:,3)), 100*sum(cnt(:,3))/sum(cnt(:)));
end
