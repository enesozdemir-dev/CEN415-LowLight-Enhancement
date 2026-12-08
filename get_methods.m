function methods = get_methods()
%GET_METHODS  Classical enhancement methods compared in this project.
%   Each row: {name, function handle, course week(s)}.
%   Shared by run_all.m (paired LOL) and run_unpaired.m (DICM / LIME).
%
%   Author: Enes Ozdemir (own code)

methods = {
    'HE_RGB',      @(I) enh_he_rgb(I),               'W2 + W1'
    'HE',          @(I) enh_he(I),                   'W2 + W1'
    'CLAHE',       @(I) enh_clahe(I, 0.01, [8 8]),   'W2 + W1'
    'Gamma',       @(I) enh_gamma(I, 0.4),           'W2'
    'MSR',         @(I) enh_msr(I, [15 80 250]),     'W3'
    'Homomorphic', @(I) enh_homomorphic(I),          'W4'
};
end
