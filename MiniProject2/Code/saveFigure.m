function saveFigure(fig, path)
%SAVEFIGURE  Save a figure as png/jpg with white background.
set(fig, 'Color', 'w');
try
    exportgraphics(fig, path, 'Resolution', 200);
catch
    saveas(fig, path);
end
end
