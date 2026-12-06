function [pred, scores] = predictFiles(net, files, prep)
%PREDICTFILES  Class prediction for a list of BIL files (one image at a time).
%   scores = softmax probabilities, columns follow net.Layers(end).Classes.
classes = net.Layers(end).Classes;
files   = string(files(:));
scores  = zeros(numel(files), numel(classes));
for i = 1:numel(files)
    X = readSample(char(files(i)), prep);
    scores(i, :) = predict(net, X);
end
[~, idx] = max(scores, [], 2);
pred = classes(idx);
end
