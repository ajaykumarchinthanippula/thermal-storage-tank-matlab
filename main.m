% Thermal energy storage tank: height and insulation thickness.
% Molten salt (KCl-MgCl2) flows through a bed of granite rocks.
clear; close all; clc;
p = tank_data();
N = 800;                                   % cells along the tank height

%% 1. Smallest possible tank
fprintf('Salt flow rate %.0f kg/s, smallest volume %.0f m^3, smallest height %.2f m\n\n', ...
    p.m_dot, p.V_min, p.H_min);

%% 2. Check the solver against the exact solution (first discharge, H = 43 m)
fprintf('Cells   Largest outlet error (deg C)\n');
for n = [100 200 400 800 1600]
    T0 = p.TH * ones(n+1, 1);
    [t, T_out] = run_tank(p, 43, T0, T0, p.TL, p.t_dis);
    late = t > p.t_dis/2;                  % the outlet stays at TH before this
    fprintf('%5d   %.3f\n', n, max(abs(T_out(late) - tank_exact(p, 43, t(late)))));
end

%% 3. Outlet temperature after 6 h of discharge, first cycle and repeated cycles
heights = [40.42 41.43 42 42.44 43 44.46];
figure('Color', 'w'); hold on;
fprintf('\nHeight (m)  First cycle  30th cycle (deg C)\n');
for H = heights
    [T_end, t, T_out] = cycle_tank(p, H, 30, N);
    fprintf('%9.2f  %11.1f  %10.1f\n', H, T_end(1), T_end(end));
    plot(t/3600, T_out, 'LineWidth', 1.5, 'DisplayName', sprintf('H = %.2f m', H));
end
plot([0 6], [p.T_cut p.T_cut], 'k--', 'DisplayName', 'Cutoff');
grid on; ylim([640 725]); legend('Location', 'southwest');
xlabel('Discharge time (h)'); ylabel('Outlet temperature (deg C)');
title('Discharge after repeated cycles');

last = @(v) v(end);
H_need = fzero(@(H) last(cycle_tank(p, H, 15, N)) - p.T_cut, [41 43], optimset('TolX', 1e-3));
H = 43;
[T_end, ~, T_out] = cycle_tank(p, H, 30, N);
fprintf('Height needed for %d deg C: %.1f m. Chosen: %d m, H/D = %.2f\n', p.T_cut, H_need, H, H/p.D);
fprintf('Energy delivered at %d m: %.1f%% of the design value\n\n', H, ...
    100 * (mean(T_out) - p.TL) / (p.TH - p.TL));

%% 4. Insulation
[L, q] = insulation_steady(p);
fprintf('Insulation for %d deg C outside, steady state: %.2f m, side heat loss %.0f kW\n', ...
    p.T_safe, L, q*H/1000);

t = (0:3600:90*86400)';                    % 90 days in 1 h steps
L_short = 1.27;
T_short = insulation_transient(p, L_short, t, 'linear');
T_long  = insulation_transient(p, L, t, 'linear');
fprintf('Outside temperature (deg C)   6 h    1 day  90 days\n');
fprintf('  %.2f m                   %6.1f   %6.1f   %6.1f\n', L_short, T_short([7 25 end]));
fprintf('  %.2f m                   %6.1f   %6.1f   %6.1f\n', L, T_long([7 25 end]));
fprintf('Time for heat to cross %.2f m: about %.0f days\n', L_short, ...
    L_short^2 * p.rho_i * p.cp_i / p.k_i / 86400);

figure('Color', 'w');
plot(t/86400, T_short, t/86400, T_long, 'LineWidth', 1.5); hold on;
plot([0 90], [p.T_safe p.T_safe], 'k--'); grid on; ylim([30 60]);
xlabel('Time (days)'); ylabel('Outside surface temperature (deg C)');
legend(sprintf('%.2f m', L_short), sprintf('%.2f m', L), 'Safe limit', 'Location', 'southeast');
title('Outside of the insulation with a 720 deg C wall');
