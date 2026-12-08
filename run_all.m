%RUN_ALL  CEN 415 Course Project - Low-Light Image Enhancement
%   Benchmarking Retinexformer [1] against classical techniques on LOL (eval15).
%
%   Steps:
%     1) run every classical method on data/LOL/eval15/low  -> results/<Method>/
%     2) (Retinexformer outputs are produced separately in Python and copied
%        to results/Retinexformer/ - see README.md)
%     3) compute PSNR / SSIM / runtime            -> results/*.csv
%     4) produce figures for the slides & report  -> figures/
%
%   [1] Y. Cai et al., "Retinexformer: One-stage Retinex-based Transformer for
%       Low-light Image Enhancement," ICCV 2023, pp. 12504-12513.
%
%   Author: Enes Ozdemir (own code)

clear; clc; close all;
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'methods'));

%% Configuration
cfg.lowDir    = fullfile(root, 'data', 'LOL', 'eval15', 'low');
cfg.highDir   = fullfile(root, 'data', 'LOL', 'eval15', 'high');
cfg.resultDir = fullfile(root, 'results');
cfg.figDir    = fullfile(root, 'figures');

% Classical methods: {name, function handle, course week}  (see get_methods.m)
cfg.methods = get_methods();

% Average Retinexformer runtime (s/image) measured in Python; NaN if unknown
cfg.retinexformerRuntime = NaN;

% Images shown in the visual comparison figures (indices in eval15)
cfg.showIdx = [1 5 10];

assert(isfolder(cfg.lowDir), ...
    'Dataset not found: %s  (see README.md, step 2)', cfg.lowDir);
if ~isfolder(cfg.resultDir), mkdir(cfg.resultDir); end
if ~isfolder(cfg.figDir),    mkdir(cfg.figDir);    end

%% 1) Classical methods
run_classical(cfg);

%% 3) Evaluation
summary = evaluate_all(cfg);
disp(summary);

%% 4) Figures
make_figures(cfg);
fprintf('\nDone. Tables in %s, figures in %s\n', cfg.resultDir, cfg.figDir);
