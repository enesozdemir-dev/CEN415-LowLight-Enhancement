function summary = evaluate_all(cfg)
%EVALUATE_ALL  Full-reference evaluation against the normal-light ground truth.
%   PSNR = 10 log10( MAX^2 / MSE )               (MAX = 1 for double images)
%   SSIM = mean over R,G,B of MATLAB ssim()       (Wang et al., 2004)
%   Rows: Input (no enhancement), every classical method, Retinexformer
%   (only if results/Retinexformer/ contains images).
%
%   Writes results/metrics_per_image.csv, results/summary.csv and
%   figures/bar_psnr_ssim.png
%
%   Author: Enes Ozdemir (own code)

files = dir(fullfile(cfg.highDir, '*.png'));

methods = [{'Input'}; cfg.methods(:,1)];
rfDir = fullfile(cfg.resultDir, 'Retinexformer');
if isfolder(rfDir) && ~isempty(dir(fullfile(rfDir, '*.png')))
    methods{end+1} = 'Retinexformer';
else
    warning('results/Retinexformer is empty - evaluating classical methods only.');
end

rows = {};
for k = 1:numel(files)
    gt = im2double(imread(fullfile(files(k).folder, files(k).name)));
    for m = 1:numel(methods)
        if strcmp(methods{m}, 'Input')
            p = fullfile(cfg.lowDir, files(k).name);
        else
            p = fullfile(cfg.resultDir, methods{m}, files(k).name);
        end
        out = im2double(imread(p));
        if ~isequal(size(out), size(gt))
            out = imresize(out, [size(gt,1) size(gt,2)]);
        end
        out = min(max(out, 0), 1);

        P = psnr(out, gt);
        S = mean([ssim(out(:,:,1), gt(:,:,1)), ...
                  ssim(out(:,:,2), gt(:,:,2)), ...
                  ssim(out(:,:,3), gt(:,:,3))]);
        rows(end+1, :) = {files(k).name, methods{m}, P, S}; %#ok<AGROW>
    end
end

T = cell2table(rows, 'VariableNames', {'Image', 'Method', 'PSNR', 'SSIM'});
writetable(T, fullfile(cfg.resultDir, 'metrics_per_image.csv'));

% ---- summary: mean +- std per method, plus runtime ----
nM = numel(methods);
PSNR_mean = zeros(nM,1); PSNR_std = zeros(nM,1);
SSIM_mean = zeros(nM,1); SSIM_std = zeros(nM,1);
Runtime_s = nan(nM,1);

rt = readtable(fullfile(cfg.resultDir, 'runtime_classical.csv'), 'TextType', 'char');
rfRt = fullfile(cfg.resultDir, 'runtime_retinexformer.csv');   % written by run_retinexformer.py
if isnan(cfg.retinexformerRuntime) && isfile(rfRt)
    tmp = readtable(rfRt, 'TextType', 'char');
    cfg.retinexformerRuntime = tmp.Runtime_s(1);
end
for m = 1:nM
    sel = strcmp(T.Method, methods{m});
    PSNR_mean(m) = mean(T.PSNR(sel)); PSNR_std(m) = std(T.PSNR(sel));
    SSIM_mean(m) = mean(T.SSIM(sel)); SSIM_std(m) = std(T.SSIM(sel));
    j = find(strcmp(rt.Method, methods{m}));
    if ~isempty(j), Runtime_s(m) = rt.Runtime_s(j); end
    if strcmp(methods{m}, 'Retinexformer'), Runtime_s(m) = cfg.retinexformerRuntime; end
end
Method = methods;
summary = table(Method, PSNR_mean, PSNR_std, SSIM_mean, SSIM_std, Runtime_s);
writetable(summary, fullfile(cfg.resultDir, 'summary.csv'));

% ---- bar chart for the slides ----
fig = figure('Color', 'w', 'Position', [100 100 1100 420]);
if exist('theme', 'file'), theme(fig, 'light'); end   % R2025a+ dark theme -> light
tiledlayout(1, 2, 'Padding', 'compact');
nexttile; bar(categorical(Method, Method), PSNR_mean);
set(gca, 'TickLabelInterpreter', 'none');
ylabel('PSNR (dB)'); title('Mean PSNR on LOL eval15'); grid on;
nexttile; bar(categorical(Method, Method), SSIM_mean);
set(gca, 'TickLabelInterpreter', 'none');
ylabel('SSIM'); title('Mean SSIM on LOL eval15'); grid on; ylim([0 1]);
exportgraphics(fig, fullfile(cfg.figDir, 'bar_psnr_ssim.png'), 'Resolution', 200);
end
