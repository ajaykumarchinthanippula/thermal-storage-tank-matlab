function p = tank_data()
%TANK_DATA  Design inputs and constant properties at 660 deg C.

% Duty
p.P_el   = 100e6;        % electric power (W)
p.eta    = 0.30;         % thermal-to-electric efficiency
p.t_dis  = 6 * 3600;     % discharge time (s), also used for charging
p.TH     = 720;          % hot temperature (deg C)
p.TL     = 600;          % cold temperature (deg C)
p.T_cut  = 660;          % lowest useful outlet temperature (deg C)

% Tank
p.D      = 30;           % diameter (m)
p.eps    = 0.36;         % void fraction
p.d      = 0.04;         % rock diameter (m)

% KCl-MgCl2 molten salt
T_K      = (p.TH + p.TL)/2 + 273;
p.rho_f  = 2363.84 - 0.474 * T_K;         % density (kg/m^3)
p.cp_f   = 1150;                          % specific heat (J/kg-K)
p.mu_f   = 1.46e-4 * exp(2230 / T_K);     % viscosity (Pa-s)
p.k_f    = 0.4;                           % conductivity (W/m-K)

% Granite
p.rho_s  = 2630;
p.cp_s   = 775;
p.k_s    = 2.79;

% Calcium silicate insulation and outside air
p.k_i    = 0.15;
p.rho_i  = 288;
p.cp_i   = 1030;
p.h_air  = 3.55;         % outside convection coefficient (W/m^2-K)
p.T_air  = 32;           % deg C
p.T_safe = 50;           % highest safe surface temperature (deg C)

% Derived quantities
p.R      = p.D / 2;
p.area   = pi * p.R^2;
p.m_dot  = p.P_el / p.eta / (p.cp_f * (p.TH - p.TL));   % kg/s
p.G      = p.m_dot / (p.eps * p.area);                  % kg/s per m^2 of pore area
p.U      = p.G / p.rho_f;                               % pore velocity (m/s)

% Smallest volume that can hold the energy (no thermocline)
C_bed    = p.eps*p.rho_f*p.cp_f + (1-p.eps)*p.rho_s*p.cp_s;    % J/m^3-K
p.V_min  = p.m_dot * p.cp_f * p.t_dis / C_bed;
p.H_min  = p.V_min / p.area;

% Salt-to-rock heat transfer, with a correction for conduction inside the rock
Re       = p.G * p.d * p.eps / ((1-p.eps) * p.mu_f);
Pr       = p.mu_f * p.cp_f / p.k_f;
h        = 0.191 * p.G * p.cp_f * Re^-0.278 * Pr^(-2/3);
p.Bi     = h * (p.d/2) / p.k_s;
p.h      = h / (1 + p.Bi/5);
s        = 6 * (1-p.eps) / p.d;                         % rock surface per volume (1/m)
p.a      = p.h * s / (p.eps * p.rho_f * p.cp_f);        % 1/s, salt side
p.b      = p.h * s / ((1-p.eps) * p.rho_s * p.cp_s);    % 1/s, rock side
end
