function run_classical(cfg)
%RUN_CLASSICAL  Apply every classical method to all low-light test images,
%   save outputs to results/<Method>/ and record mean runtime per image.
%
%   Author: Enes Ozdemir (own code)

files = dir(fullfile(cfg.lowDir, '*.png'));
assert(~isempty(files), 'No .png images in %s', cfg.lowDir);

nM = size(cfg.methods, 1);
meanTime = zeros(nM, 1);

for m = 1:nM
    name = cfg.methods{m, 1};
    f    = cfg.methods{m, 2};
    outDir = fullfile(cfg.resultDir, name);
    if ~isfolder(outDir), mkdir(outDir); end

    % warm-up call so that first-call overhead does not bias the timing
    f(im2double(imread(fullfile(files(1).folder, files(1).name))));

    t = zeros(numel(files), 1);
    for k = 1:numel(files)
        I = im2double(imread(fullfile(files(k).folder, files(k).name)));
        tic;
        out = f(I);
        t(k) = toc;
        imwrite(out, fullfile(outDir, files(k).name));
    end
    meanTime(m) = mean(t);
    fprintf('%-12s  %3d images  %.4f s/image\n', name, numel(files), meanTime(m));
end

T = table(cfg.methods(:,1), meanTime, 'VariableNames', {'Method', 'Runtime_s'});
writetable(T, fullfile(cfg.resultDir, 'runtime_classical.csv'));
end
