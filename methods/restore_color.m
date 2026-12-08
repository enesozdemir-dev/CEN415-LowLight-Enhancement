function out = restore_color(I, V, Vnew)
%RESTORE_COLOR  Put an enhanced brightness channel back into an RGB image by
%   scaling all channels with the same gain  k = Vnew / V  (Week 1 - Color).
%   Equal gain keeps the R:G:B ratios, i.e. the hue is preserved.
%
%   Author: Enes Ozdemir (own code)

k = Vnew ./ max(V, 1e-3);
out = I .* k;
out = min(max(out, 0), 1);
end
