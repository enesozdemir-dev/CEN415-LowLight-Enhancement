function make_figures(cfg)
%MAKE_FIGURES  Qualitative figures for the presentation and the report.
%   figures/compare_<img>.png    : Input | methods | GT, with PSNR in titles
%   figures/histograms_<img>.png : histograms of V channel (Week 2)
%
%   Author: Enes Ozdemir (own code)

files = dir(fullfile(cfg.lowDir, '*.png'));
methods = cfg.methods(:,1)';
if isfolder(fullfile(cfg.resultDir, 'Retinexformer')) && ...
        ~isempty(dir(fullfile(cfg.resultDir, 'Retinexformer', '*.png')))
    methods{end+1} = 'Retinexformer';
end

for idx = cfg.showIdx(cfg.showIdx <= numel(files))
    name = files(idx).name;
    [~, base] = fileparts(name);
    low = im2double(imread(fullfile(cfg.lowDir, name)));
    gt  = im2double(imread(fullfile(cfg.highDir, name)));

    panels = [{'Input'}, methods, {'Ground truth'}];
    imgs   = cell(size(panels));
    imgs{1} = low; imgs{end} = gt;
    for m = 1:numel(methods)
        imgs{m+1} = im2double(imread(fullfile(cfg.resultDir, methods{m}, name)));
    end

    % ---- side-by-side comparison ----
    n = numel(panels); nc = 3; nr = ceil(n / nc);
    fig = figure('Color', 'w', 'Position', [50 50 1200 300*nr]);
    if exist('theme', 'file'), theme(fig, 'light'); end
    tiledlayout(nr, nc, 'TileSpacing', 'compact', 'Padding', 'compact');
    for p = 1:n
        nexttile; imshow(imgs{p});
        if p == 1 || p == n
            title(panels{p}, 'Interpreter', 'none');
        else
            title(sprintf('%s  (%.2f dB)', panels{p}, psnr(min(max(imgs{p},0),1), gt)), ...
                  'Interpreter', 'none');
        end
    end
    exportgraphics(fig, fullfile(cfg.figDir, ['compare_' base '.png']), 'Resolution', 150);
    close(fig);

    % ---- histograms (why HE / CLAHE work) ----
    show = {'Input', low; 'HE', imgs{1+find(strcmp(methods,'HE'))}; ...
            'CLAHE', imgs{1+find(strcmp(methods,'CLAHE'))}; 'Ground truth', gt};
    fig = figure('Color', 'w', 'Position', [50 50 1200 280]);
    if exist('theme', 'file'), theme(fig, 'light'); end
    tiledlayout(1, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
    for p = 1:size(show, 1)
        nexttile; hsv = rgb2hsv(show{p,2});
        [cnt, x] = imhist(hsv(:,:,3), 256);
        area(x, cnt, 'EdgeColor', 'none', 'FaceColor', [0.2 0.45 0.8]);
        xlim([0 1]); ylim([0 max(cnt(2:end-1)) * 1.05 + 1]);
        xlabel('Brightness (V)'); title(show{p,1}); grid on;
    end
    exportgraphics(fig, fullfile(cfg.figDir, ['histograms_' base '.png']), 'Resolution', 150);
    close(fig);
end
end
