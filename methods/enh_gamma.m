function out = enh_gamma(I, g)
%ENH_GAMMA  Power-law (gamma) transformation  s = r^gamma
%   (Week 2 - Point Operations). gamma < 1 brightens dark regions.
%   Applied to all channels with the same exponent, which roughly preserves hue.
%
%   Author: Enes Ozdemir (own code)

if nargin < 2, g = 0.4; end
out = I .^ g;
end
