function T = tank_exact(p, H, t)
%TANK_EXACT  Outlet salt temperature for a tank that starts at TH everywhere.
%   Exact solution of the Schumann equations for a step change at the inlet.

T   = p.TH * ones(size(t));
xi  = p.a * H / p.U;
for i = 1:numel(t)
    eta = p.b * (t(i) - H/p.U);
    if eta > 0
        % besseli(0,x,1) is scaled by exp(-x), which avoids overflow
        f = @(s) exp(-(sqrt(s) - sqrt(eta)).^2) .* besseli(0, 2*sqrt(s*eta), 1);
        cooled = 1 - integral(f, 0, xi, 'AbsTol', 1e-10, 'RelTol', 1e-10);
        T(i) = p.TH - (p.TH - p.TL) * cooled;
    end
end
end
