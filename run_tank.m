function [t, T_out, Tf, Ts] = run_tank(p, H, Tf, Ts, T_in, t_end)
%RUN_TANK  Salt and rock temperatures while salt flows from z = 0 to z = H.
%   Tf, Ts: starting salt and rock temperatures at N+1 equally spaced points
%   T_in:   inlet temperature, t_end: duration (s)
%   Returns the outlet temperature T_out at times t, and the final profiles.
%
%   Each step moves the salt by exactly one cell, so the flow adds no numerical
%   smearing. Half of the salt-rock heat exchange is done before the move and
%   half after it, using the exact solution for two bodies exchanging heat.

N  = numel(Tf) - 1;
dt = (H/N) / p.U;
n  = round(t_end / dt);
t     = (0:n)' * dt;
T_out = zeros(n+1, 1);
Tf(1) = T_in;
T_out(1) = Tf(end);

for i = 1:n
    [Tf, Ts] = exchange(Tf, Ts, p, dt/2);
    Tf = [T_in; Tf(1:N)];
    [Tf, Ts] = exchange(Tf, Ts, p, dt/2);
    Tf(1) = T_in;
    T_out(i+1) = Tf(end);
end
end

function [Tf, Ts] = exchange(Tf, Ts, p, dt)
T_eq = (p.b*Tf + p.a*Ts) / (p.a + p.b);
gap  = (Tf - Ts) * exp(-(p.a + p.b) * dt);
Tf   = T_eq + gap * p.a / (p.a + p.b);
Ts   = T_eq - gap * p.b / (p.a + p.b);
end
