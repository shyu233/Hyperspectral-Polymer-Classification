function hdr = readEnviHeader(hdrFile)
%READENVIHEADER  Minimal, dependency-free parser for an ENVI .hdr text file.
%   Returns the fields needed to decode the matching binary .bil file.

txt = fileread(hdrFile);

hdr.samples      = getNum(txt, 'samples');            % columns (W)
hdr.lines        = getNum(txt, 'lines');              % rows (H)
hdr.bands        = getNum(txt, 'bands');              % spectral bands
hdr.headerOffset = getNum(txt, 'header offset', 0);   % bytes to skip
hdr.dataType     = getNum(txt, 'data type');          % ENVI code (12 = uint16)
hdr.byteOrder    = getNum(txt, 'byte order', 0);      % 0 little-endian, 1 big-endian
hdr.scaleFactor  = getNum(txt, 'reflectance scale factor', NaN);

tok = regexp(txt, '(?im)^\s*interleave\s*=\s*([A-Za-z]+)', 'tokens', 'once');
if isempty(tok), error('readEnviHeader:noInterleave', 'No interleave in %s', hdrFile); end
hdr.interleave = lower(tok{1});

tok = regexp(txt, '(?is)wavelength\s*=\s*\{([^}]*)\}', 'tokens', 'once');
if isempty(tok)
    hdr.wavelength = nan(1, hdr.bands);
else
    s = regexprep(tok{1}, '\s', '');
    hdr.wavelength = str2double(strsplit(s, ','));
end

tok = regexp(txt, '(?is)description\s*=\s*\{([^}]*)\}', 'tokens', 'once');
if isempty(tok), hdr.description = ''; else, hdr.description = strtrim(tok{1}); end
end

function v = getNum(txt, key, default)
tok = regexp(txt, ['(?im)^\s*' key '\s*=\s*([-+0-9.eE]+)'], 'tokens', 'once');
if isempty(tok)
    if nargin < 3
        error('readEnviHeader:missingKey', 'Header key "%s" not found.', key);
    end
    v = default;
else
    v = str2double(tok{1});
end
end
