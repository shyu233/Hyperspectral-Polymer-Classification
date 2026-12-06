function writeMetricDefinitions(path)
%WRITEMETRICDEFINITIONS  Plain-text definitions of every metric in the result files.
txt = {
'METRIC DEFINITIONS (K = 4 classes; C = confusion matrix, rows = true, columns = predicted)'
''
'For class k treated as positive and all other classes as negative:'
'  TP = C(k,k); FP = sum of column k minus TP; FN = sum of row k minus TP'
''
'Accuracy / OverallAccuracy : number of correct predictions / number of predictions = trace(C)/sum(C)'
'Precision (class k)        : TP/(TP+FP)  - of the images predicted as k, the share that really is k'
'Recall (class k)          : TP/(TP+FN)  - of the images that really are k, the share found (class-wise accuracy)'
'F1 (class k)               : 2*Precision*Recall/(Precision+Recall)'
'Undefined cases            : if a denominator is 0 (class never predicted / never present) the value is set to 0'
'MacroPrecision/Recall/F1   : unweighted mean of the four class values'
'MeanClassAccuracy         : mean of class-wise accuracy = macro recall (balanced accuracy)'
'WeightedF1                 : mean of class F1 weighted by the number of true images of the class'
'Loss                       : mean cross-entropy, -log(probability assigned to the true class)'
''
'Column prefixes in experiment files: Train* = training images (no augmentation), Val* = validation images.'
'_mean/_std                 : mean and standard deviation over the repeated runs (different seeds).'
'NumLearnables              : number of trainable parameters of the network.'
};
fid = fopen(path, 'w');  fprintf(fid, '%s\n', txt{:});  fclose(fid);
end
