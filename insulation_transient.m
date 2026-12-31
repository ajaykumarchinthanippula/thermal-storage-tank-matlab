function T_skin = insulation_transient(p, L, t, start)
%INSULATION_TRANSIENT  Outside surface temperature at the times in t (s).
%   Radial conduction, implicit finite volumes, inner wall held at TH.
%   t must be equally spaced and start at 0.
%   start: 'linear' (TH inside to T_air outside) or 'cold' (all at T_air)

n  = 200;
re = linspace(p.R, p.R + L, n+1)';     % cell edges
rc = (re(1:n) + re(2:n+1)) / 2;        % cell centres
dr = L / n;
dt = t(2) - t(1);

C  = p.rho_i * p.cp_i * (re(2:n+1).^2 - re(1:n).^2) / 2 / dt;
Gi = p.k_i * re(1) / (dr/2);                          % wall to first cell
G  = p.k_i * re(2:n) / dr;                            % between cells
Go = re(n+1) / (dr/2/p.k_i + 1/p.h_air);              % last cell to air

lower = [G; 0];
upper = [0; G];
main  = C + [Gi; G] + [G; Go];
A = spdiags([-lower, main, -upper], -1:1, n, n);

if strcmp(start, 'linear')
    T = p.TH - (p.TH - p.T_air) * (rc - p.R) / L;
else
    T = p.T_air * ones(n, 1);
end

T_skin = zeros(size(t));
T_skin(1) = p.T_air;
for i = 2:numel(t)
    rhs = C .* T;
    rhs(1) = rhs(1) + Gi * p.TH;
    rhs(n) = rhs(n) + Go * p.T_air;
    T = A \ rhs;
    T_skin(i) = p.T_air + Go * (T(n) - p.T_air) / (p.h_air * re(n+1));
end
end
