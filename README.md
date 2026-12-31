# Thermal energy storage tank design (MATLAB)

Sizing of a molten salt and rock storage tank for a 100 MW power plant that must run for 6 hours from stored heat. The code finds the tank height that keeps the outlet salt hot enough, and the insulation thickness that keeps the outside safe to touch.

![Outlet temperature for four tank heights, and outside temperature for two insulation thicknesses](figures/results.svg)

## Design result

| Item | Value |
|---|---|
| Tank | 30 m diameter, 43 m high (H/D = 1.43, limit 1.5) |
| Salt flow rate | 2,415 kg/s |
| Outlet temperature after 6 h | 670 °C (cutoff 660 °C) |
| Energy delivered | 97% of the design value |
| Insulation | 1.50 m of calcium silicate |

## Inputs

100 MW electric at 30% efficiency, 720 °C hot, 600 °C cold, 6 h charge and 6 h discharge. The salt is KCl-MgCl2 and the bed is 4 cm granite rock with 36% void space. All values are in `tank_data.m`.

## Tank height

The salt and rock temperatures follow the Schumann equations:

$$\varepsilon\rho_f c_f\left(\frac{\partial T_f}{\partial t} + U\frac{\partial T_f}{\partial z}\right) = h s (T_s - T_f), \quad (1-\varepsilon)\rho_s c_s\frac{\partial T_s}{\partial t} = h s (T_f - T_s)$$

Here s is the rock surface area per unit volume. The heat transfer coefficient is divided by 1 + Bi/5 to allow for conduction inside each rock.

| Height (m) | First discharge (°C) | After repeated cycles (°C) |
|---|---|---|
| 40.42 (smallest possible) | 658.4 | 646.9 |
| 41.43 | 674.9 | 657.4 |
| 42.00 | 683.4 | 662.6 |
| 42.44 | 689.4 | 666.3 |
| 43.00 | 696.2 | 670.4 |
| 44.46 | 709.2 | 679.1 |

A tank that starts fully hot looks better than it is. After a few charge and discharge cycles, a band of partly heated rock stays in the tank and the outlet cools sooner. The design uses the repeated-cycle values, which need at least 41.7 m.

**Check.** The first discharge has an exact solution. The largest outlet error falls from 6.1 °C with 100 cells to 0.23 °C with 800 cells and 0.09 °C with 1,600. The results above use 800 cells.

## Insulation

| Thickness (m) | Outside after 6 h (°C) | After 1 day (°C) | After 90 days (°C) |
|---|---|---|---|
| 1.27 | 49.7 | 52.0 | 53.3 |
| 1.50 | 47.0 | 49.0 | 50.0 |

Both cases start with a straight-line temperature profile, from 720 °C at the wall to 32 °C outside. A 6-hour calculation suggests that 1.27 m is enough. Heat takes about 37 days to cross that thickness, so 6 hours is too short to judge it. With the wall held at 720 °C, the outside of 1.27 m rises above the 50 °C limit within a day, so 1.50 m is needed.

## Files

| File | Purpose |
|---|---|
| `main.m` | Runs the design, the checks and the plots |
| `tank_data.m` | Inputs and properties |
| `run_tank.m` | One charge or discharge |
| `cycle_tank.m` | Repeated cycles |
| `tank_exact.m` | Exact solution for the first discharge |
| `insulation_steady.m` | Steady-state thickness |
| `insulation_transient.m` | Outside temperature over time |

Run `main` in MATLAB. No toolboxes are needed. The results above were produced with GNU Octave 8.4.

## Limits of the model

- Properties are constant, heat loss through the wall is left out of the tank model, and heat conduction along the tank is ignored.
- Granite contains quartz, which changes structure near 573 °C, so the rock would need testing at these temperatures.
- A real design would use several insulation layers and allow for salt corrosion and tank stress.

## References

- Schumann (1929), heat transfer in a packed bed
- Van Lew, Li, Chan, Karaki and Stephens, "Analysis of heat storage and delivery of a thermocline tank having solid filler material," *Journal of Solar Energy Engineering* 133 (2011). [doi:10.1115/1.4003685](https://doi.org/10.1115/1.4003685)

## Background

This began as a graduate course project on thermal energy storage. The tank model here was written new from the published equations, and the insulation study was extended beyond 6 hours.

## License

[MIT](LICENSE)
