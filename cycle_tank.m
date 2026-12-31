function [T_end, t, T_out, T_chg] = cycle_tank(p, H, n_cycles, N)
%CYCLE_TANK  Repeated discharge and charge, starting from a fully hot tank.
%   Cold salt enters the bottom on discharge; hot salt enters the top on charge.
%   T_end: outlet temperature at the end of each discharge
%   t, T_out: outlet temperature during the last discharge
%   T_chg: outlet temperature at the end of the last charge

Tf = p.TH * ones(N+1, 1);
Ts = Tf;
T_end = zeros(n_cycles, 1);
for c = 1:n_cycles
    [t, T_out, Tf, Ts] = run_tank(p, H, Tf, Ts, p.TL, p.t_dis);
    T_end(c) = T_out(end);
    % Flip the tank so that the charge flow also runs from z = 0 to z = H
    [~, T_c, Tf, Ts] = run_tank(p, H, flipud(Tf), flipud(Ts), p.TH, p.t_dis);
    Tf = flipud(Tf);
    Ts = flipud(Ts);
    T_chg = T_c(end);
end
end
