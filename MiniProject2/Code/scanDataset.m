function T = scanDataset(cfg)
%SCANDATASET  Inventory of all images: path, class (from folder), scan/fragment id, size.
%   Class labels come ONLY from the parent folder name.
%   GroupKey = "<class>_scan<id>" is used to keep fragments of the same
%   scan together when splitting.

File = strings(0,1); Class = strings(0,1); GroupKey = strings(0,1);
ScanID = zeros(0,1); FragID = zeros(0,1);
Height = zeros(0,1); Width = zeros(0,1); Bands = zeros(0,1);
uniq = 0;

for k = 1:numel(cfg.classNames)
    cls = cfg.classNames{k};
    folder = fullfile(cfg.dataRoot, cls);
    if ~isfolder(folder)
        error('scanDataset:noFolder', ...
              ['Class folder not found: %s\nEdit cfg.dataRoot in config_project.m ' ...
               '(folder that contains HDPE, PET, PP, PS).'], folder);
    end
    d = dir(fullfile(folder, '*.bil'));
    [~, order] = sort({d.name});
    d = d(order);
    for i = 1:numel(d)
        [~, nm] = fileparts(d(i).name);
        hdr = readEnviHeader(fullfile(d(i).folder, [nm '.hdr']));
        tok = regexp(nm, 'scan(\d+)_frag(\d+)', 'tokens', 'once');
        if isempty(tok)
            uniq = uniq + 1;                       % unknown naming: own group
            scanId = -uniq; fragId = 0;
        else
            scanId = str2double(tok{1}); fragId = str2double(tok{2});
        end
        File(end+1,1)     = string(fullfile(d(i).folder, d(i).name)); %#ok<AGROW>
        Class(end+1,1)    = string(cls);                              %#ok<AGROW>
        ScanID(end+1,1)   = scanId;                                   %#ok<AGROW>
        FragID(end+1,1)   = fragId;                                   %#ok<AGROW>
        GroupKey(end+1,1) = string(sprintf('%s_scan%04d', cls, scanId)); %#ok<AGROW>
        Height(end+1,1)   = hdr.lines;                                %#ok<AGROW>
        Width(end+1,1)    = hdr.samples;                              %#ok<AGROW>
        Bands(end+1,1)    = hdr.bands;                                %#ok<AGROW>
    end
end
Class = categorical(Class, cfg.classNames);
T = table(File, Class, ScanID, FragID, GroupKey, Height, Width, Bands);

if any(T.Bands ~= cfg.numOriginalBands)
    warning('scanDataset:bands', 'Some images do not have %d bands.', cfg.numOriginalBands);
end
end
