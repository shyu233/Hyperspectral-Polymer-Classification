function layers = buildCNN(inputSize, hp, numClasses)
%BUILDCNN  2-D CNN built from the options in hp (same option names as the
%   course example deepldemo.m):
%     [conv -> (BatchNorm) -> ReLU -> maxpool] x numel(hp.convNumFilters)
%     -> (global average pooling) -> (extra FC + ReLU) -> (dropout)
%     -> FC(numClasses) -> softmax -> classification layer
%   inputSize = [HT WT 10].
%
%   Why these pieces
%     conv + ReLU     learn local spatial/spectral patterns across the 10 bands
%     BatchNorm       stabilises/speeds training with only 140 training images
%     maxpool         downsampling: halves H and W, adds small shift tolerance
%     global avg pool turns an HxW feature map into one number per filter
%                     (few parameters -> less overfitting than flatten + big FC);
%                     switch hp.useGlobalAvgPool=false to flatten like deepldemo.m
%     dropout         randomly silences features during training (regulariser)

layers = imageInputLayer(inputSize, 'Normalization', 'none', 'Name', 'input');
nBlocks = numel(hp.convNumFilters);
for b = 1:nBlocks
    fs  = hp.convFilterSizes(min(b, numel(hp.convFilterSizes)));
    blk = convolution2dLayer(fs, hp.convNumFilters(b), 'Padding', 'same', ...
                             'Name', sprintf('conv%d', b));
    if hp.useBatchNorm
        blk = [blk; batchNormalizationLayer('Name', sprintf('bn%d', b))]; %#ok<AGROW>
    end
    blk = [blk
           reluLayer('Name', sprintf('relu%d', b))
           maxPooling2dLayer(hp.poolSize, 'Stride', hp.stride, 'Name', sprintf('pool%d', b))];
    layers = [layers; blk]; %#ok<AGROW>
end
if hp.useGlobalAvgPool
    layers = [layers; globalAveragePooling2dLayer('Name', 'gap')];
end
for j = 1:numel(hp.fcLayerSize)
    layers = [layers
              fullyConnectedLayer(hp.fcLayerSize(j), 'Name', sprintf('fc_hidden%d', j))
              reluLayer('Name', sprintf('relu_fc%d', j))]; %#ok<AGROW>
end
if hp.useDropout
    layers = [layers; dropoutLayer(hp.dropoutProb, 'Name', 'drop')];
end
layers = [layers
          fullyConnectedLayer(numClasses, 'Name', 'fc')
          softmaxLayer('Name', 'softmax')
          classificationLayer('Name', 'classoutput')];
end
