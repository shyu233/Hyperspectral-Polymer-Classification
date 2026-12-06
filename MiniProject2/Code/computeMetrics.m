function m = computeMetrics(yTrue, yPred, classNames, scores)
%COMPUTEMETRICS  Confusion matrix and all required classification metrics.
%   Rows of C = TRUE class, columns = PREDICTED class (class order = classNames).
%   For class k treated as positive and all others as negative:
%       TP = C(k,k)   FP = sum(C(:,k)) - TP   FN = sum(C(k,:)) - TP
%       Precision = TP/(TP+FP)   Recall = TP/(TP+FN)   F1 = 2PR/(P+R)
%   Undefined cases (zero denominator) are set to 0 (never NaN) and flagged
%   in m.undefinedPrecision / m.undefinedRecall / m.undefinedF1.
%   Accuracy = trace(C)/sum(C).  Macro = unweighted mean over classes.
%   Weighted F1 = mean of class F1 weighted by class support.
%   Mean class-wise accuracy = macro recall (a.k.a. balanced accuracy).
%   If scores (N x K probabilities) are given, mean cross-entropy loss is added.

K  = numel(classNames);
ti = double(categorical(cellstr(yTrue(:)), classNames));
pj = double(categorical(cellstr(yPred(:)), classNames));
C  = accumarray([ti pj], 1, [K K]);

TP = diag(C);
FP = sum(C, 1)' - TP;
FN = sum(C, 2)  - TP;
support = sum(C, 2);

prec = TP ./ (TP + FP);   undefP = (TP + FP) == 0;   prec(undefP) = 0;
rec  = TP ./ (TP + FN);   undefR = (TP + FN) == 0;   rec(undefR)  = 0;
den  = prec + rec;
f1   = 2 * prec .* rec ./ den;   undefF = den == 0;  f1(undefF) = 0;

m.classNames = classNames(:)';
m.confusion  = C;
m.accuracy   = sum(TP) / sum(C(:));
m.precision  = prec;   m.recall = rec;   m.f1 = f1;   m.support = support;
m.macroPrecision = mean(prec);
m.macroRecall    = mean(rec);
m.macroF1        = mean(f1);
m.weightedF1     = sum(support .* f1) / sum(support);
m.meanClassAccuracy = m.macroRecall;
m.undefinedPrecision = undefP;  m.undefinedRecall = undefR;  m.undefinedF1 = undefF;
m.classwise = table(classNames(:), support, prec, rec, f1, ...
    'VariableNames', {'Class', 'Support', 'Precision', 'Recall', 'F1'});

if nargin > 3 && ~isempty(scores)
    p = scores(sub2ind(size(scores), (1:numel(ti))', ti));
    m.loss = mean(-log(max(p, 1e-12)));
else
    m.loss = NaN;
end
end
