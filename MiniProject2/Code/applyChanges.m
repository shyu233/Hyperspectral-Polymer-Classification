function hp = applyChanges(hp, changes)
%APPLYCHANGES  Copy every field of the struct "changes" into the option struct hp.
%   Used to define "reference configuration + ONE changed factor".
fn = fieldnames(changes);
for i = 1:numel(fn)
    hp.(fn{i}) = changes.(fn{i});
end
end
