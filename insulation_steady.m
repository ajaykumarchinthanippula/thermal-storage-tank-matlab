function [L, q] = insulation_steady(p)
%INSULATION_STEADY  Thickness L (m) that keeps the outside at T_safe forever.
%   q is the heat loss per metre of tank height (W/m).

f = @(r2) p.k_i * (p.TH - p.T_safe) ./ log(r2/p.R) - p.h_air * r2 * (p.T_safe - p.T_air);
r2 = fzero(f, [p.R + 1e-3, 2*p.R]);
L = r2 - p.R;
q = 2*pi * p.k_i * (p.TH - p.T_safe) / log(r2/p.R);
end
