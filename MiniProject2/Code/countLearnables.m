function n = countLearnables(net)
%COUNTLEARNABLES  Number of trainable parameters (weights, biases, BN scale/offset).
n = 0;
L = net.Layers;
for i = 1:numel(L)
    for p = {'Weights', 'Bias', 'Scale', 'Offset'}
        if isprop(L(i), p{1}) && ~isempty(L(i).(p{1})), n = n + numel(L(i).(p{1})); end
    end
end
end
