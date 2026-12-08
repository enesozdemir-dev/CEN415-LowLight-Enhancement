%RUN_UNPAIRED  Generalization test on real low-light photos WITHOUT ground truth.
%   Data sets (standard unpaired benchmarks in low-light enhancement papers):
%     LIME : 10 images  (Guo et al., IEEE TIP 2017)
%     DICM : 64 images  (Lee et al., IEEE TIP 2013) - commercial digital cameras
%   Retinexformer was trained only on LOL, so this checks how well each method
%   transfers to a new domain. Without a reference image PSNR/SSIM cannot be used,
%   so two no-reference quality metrics are reported (lower = better):
%     NIQE    - Natural Image Quality Evaluator (Mittal et al., 2013)
%     BRISQUE - Blind/Referenceless Image Spatial Quality Evaluator (Mittal et al., 2012)
%
%   Prerequisite: Retinexformer outputs in results_unpaired/<Set>/Retinexformer
%   (retinexformer/run_retinexformer.py --in ... --out ..., see README.md)
%
%   Author: Enes Ozdemir (own code)

clear; clc; close all;
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'methods'));

sets   = {'LIME', 'DICM'};
figDir = fullfile(root, 'figures');
if ~isfolder(figDir), mkdir(figDir); end
showImg = {'1.png', '01.png'};          % one example image per set for the figure

allRows = table();
for s = 1:numel(sets)
    cfg.lowDir    = fullfile(root, 'data', 'Unpaired', sets{s});
    cfg.resultDir = fullfile(root, 'results_unpaired', sets{s});
    cfg.methods   = get_methods();
    if ~isfolder(cfg.resultDir), mkdir(cfg.resultDir); end

    fprintf('\n=== %s ===\n', sets{s});
    run_classical(cfg);
    S = evaluate_noref(cfg);
    S.Set = repmat(sets(s), height(S), 1);
    allRows = [allRows; S(:, [end 1:end-1])]; %#ok<AGROW>

    noref_figure(cfg, showImg{s}, fullfile(figDir, ['unpaired_' sets{s} '.png']));
end

writetable(allRows, fullfile(root, 'results_unpaired', 'summary_unpaired.csv'));
disp(allRows);

% ---- grouped bar chart: NIQE / BRISQUE per method and set ----
methods = unique(allRows.Method, 'stable');
N = zeros(numel(methods), numel(sets)); B = N;
for s = 1:numel(sets)
    for m = 1:numel(methods)
        r = strcmp(allRows.Set, sets{s}) & strcmp(allRows.Method, methods{m});
        N(m, s) = allRows.NIQE_mean(r);  B(m, s) = allRows.BRISQUE_mean(r);
    end
end
fig = figure('Color', 'w', 'Position', [100 100 1100 420]);
if exist('theme', 'file'), theme(fig, 'light'); end
tiledlayout(1, 2, 'Padding', 'compact');
nexttile; bar(categorical(methods, methods), N);
legend(sets, 'Location', 'northoutside', 'Orientation', 'horizontal');
set(gca, 'TickLabelInterpreter', 'none'); ylabel('NIQE (lower is better)'); grid on;
title('NIQE on unpaired real photos');
nexttile; bar(categorical(methods, methods), B);
legend(sets, 'Location', 'northoutside', 'Orientation', 'horizontal');
set(gca, 'TickLabelInterpreter', 'none'); ylabel('BRISQUE (lower is better)'); grid on;
title('BRISQUE on unpaired real photos');
exportgraphics(fig, fullfile(figDir, 'bar_niqe_brisque.png'), 'Resolution', 200);
fprintf('\nDone. Table: results_unpaired/summary_unpaired.csv, figures in %s\n', figDir);


% =========================================================================
function S = evaluate_noref(cfg)
% NIQE / BRISQUE of the input, every classical method and Retinexformer.
files = dir(fullfile(cfg.lowDir, '*.png'));
methods = [{'Input'}; cfg.methods(:,1); {'Retinexformer'}];
rt = readtable(fullfile(cfg.resultDir, 'runtime_classical.csv'), 'TextType', 'char');
rfRt = fullfile(cfg.resultDir, 'runtime_retinexformer.csv');

nM = numel(methods);
NIQE_mean = nan(nM,1); BRISQUE_mean = nan(nM,1); Runtime_s = nan(nM,1);
for m = 1:nM
    if strcmp(methods{m}, 'Input')
        d = cfg.lowDir;
    else
        d = fullfile(cfg.resultDir, methods{m});
    end
    if ~isfolder(d)
        warning('%s missing - skipped', d); continue;
    end
    n = zeros(numel(files),1); b = n;
    for k = 1:numel(files)
        I = imread(fullfile(d, files(k).name));
        n(k) = niqe(I);
        b(k) = brisque(I);
    end
    NIQE_mean(m) = mean(n); BRISQUE_mean(m) = mean(b);
    j = find(strcmp(rt.Method, methods{m}));
    if ~isempty(j), Runtime_s(m) = rt.Runtime_s(j); end
    if strcmp(methods{m}, 'Retinexformer') && isfile(rfRt)
        tmp = readtable(rfRt, 'TextType', 'char'); Runtime_s(m) = tmp.Runtime_s(1);
    end
end
Method = methods;
S = table(Method, NIQE_mean, BRISQUE_mean, Runtime_s);
S = S(~isnan(S.NIQE_mean), :);
end

function noref_figure(cfg, name, outFile)
% Input | all methods for one image, NIQE in the titles.
panels = [{'Input'}, cfg.methods(:,1)', {'Retinexformer'}];
n = numel(panels); nc = 4; nr = ceil(n / nc);
fig = figure('Color', 'w', 'Position', [50 50 1400 280*nr]);
if exist('theme', 'file'), theme(fig, 'light'); end
tiledlayout(nr, nc, 'TileSpacing', 'compact', 'Padding', 'compact');
for p = 1:n
    if p == 1
        f = fullfile(cfg.lowDir, name);
    else
        f = fullfile(cfg.resultDir, panels{p}, name);
    end
    if ~isfile(f), continue; end
    I = imread(f);
    nexttile; imshow(I);
    title(sprintf('%s  (NIQE %.2f)', panels{p}, niqe(I)), 'Interpreter', 'none');
end
exportgraphics(fig, outFile, 'Resolution', 150);
close(fig);
end
