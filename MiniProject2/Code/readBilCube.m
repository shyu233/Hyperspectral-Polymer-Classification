function [cube, hdr] = readBilCube(bilFile)
%READBILCUBE  Read one ENVI BIL/HDR pair into an H x W x B single array.
%   The .hdr next to the .bil supplies size, data type, interleave and
%   byte order.  BIL = band-interleaved-by-line: for every image line, all
%   bands of that line are stored one after another.  multibandread undoes
%   this and returns [lines x samples x bands] = [H x W x 168].
%
%   Cross-check: run_01_inspect_data.m compares this reader with the
%   supplied helper (imhypercube) to show both give the same numbers.

bilFile = char(bilFile);
[folder, name] = fileparts(bilFile);
hdrFile = fullfile(folder, [name '.hdr']);
if ~isfile(bilFile), error('readBilCube:noBil', 'File not found: %s', bilFile); end
if ~isfile(hdrFile), error('readBilCube:noHdr', 'Matching HDR not found: %s', hdrFile); end

hdr = readEnviHeader(hdrFile);

switch hdr.dataType
    case 1,  prec = 'uint8';
    case 2,  prec = 'int16';
    case 3,  prec = 'int32';
    case 4,  prec = 'single';
    case 5,  prec = 'double';
    case 12, prec = 'uint16';
    case 13, prec = 'uint32';
    otherwise, error('readBilCube:dataType', 'Unsupported ENVI data type %d', hdr.dataType);
end
if hdr.byteOrder == 0, bo = 'ieee-le'; else, bo = 'ieee-be'; end

cube = multibandread(bilFile, [hdr.lines hdr.samples hdr.bands], ...
                     [prec '=>' prec], hdr.headerOffset, hdr.interleave, bo);
cube = single(cube);   % raw digital numbers (0..65535), no rescaling
end
