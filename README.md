# SAR ADC MATLAB Model

Compare linearity, ENOB and switching energy in a 12-bit single-ended SAR ADC with a binary-weighted or bridge CDAC.

[Block diagram](figures/blockDiagram.drawio) · [Switching energy](figures/single-ended-switching-energy-comparison.png)

## Quick start

1. Add `testbench`, `sim-config`, `adc-core-models`, `cdac-models`, `switching-schemes/single-ended` and `function` (including its subfolders) to the MATLAB path.
2. Run `simFFT` to plot the spectrum and read SNDR and ENOB. The default 6+6 bridge with conventional switching gives 11.954 bits of ENOB at zero mismatch.

Choose the CDAC, mismatch and switching scheme in [ADC settings](sim-config/private/createADCParameters.m). Both CDACs support `conventional`, `mcs` and `imcs`. Only `binary` supports `split`.

## Testbenches and plots

| MATLAB testbench | Conventional | IMCS |
|---|---|---|
| [FFT spectrum](testbench/simFFT.m) | [Binary](figures/single-ended-conventional-binary-adc-frequency-spectrum.png) · [Bridge](figures/single-ended-conventional-bridge-adc-frequency-spectrum.png) | [Binary](figures/single-ended-imcs-binary-adc-frequency-spectrum.png) · [Bridge](figures/single-ended-imcs-bridge-adc-frequency-spectrum.png) |
| [INL and DNL comparison](testbench/simStaticMethodComparison.m) | [Binary](figures/single-ended-conventional-binary-inl-dnl-comparison.png) · [Bridge](figures/single-ended-conventional-bridge-inl-dnl-comparison.png) | [Binary](figures/single-ended-imcs-binary-inl-dnl-comparison.png) · [Bridge](figures/single-ended-imcs-bridge-inl-dnl-comparison.png) |
| [ENOB vs. mismatch](testbench/simEnobVsMismatch.m) | [Binary](figures/single-ended-conventional-binary-enob-vs-mismatch.png) · [Bridge](figures/single-ended-conventional-bridge-enob-vs-mismatch.png) | [Binary](figures/single-ended-imcs-binary-enob-vs-mismatch.png) · [Bridge](figures/single-ended-imcs-bridge-enob-vs-mismatch.png) |
| [ENOB Monte Carlo](testbench/simEnobMonteCarlo.m) | [Binary](figures/single-ended-conventional-binary-enob-distribution.png) · [Bridge](figures/single-ended-conventional-bridge-enob-distribution.png) | [Binary](figures/single-ended-imcs-binary-enob-distribution.png) · [Bridge](figures/single-ended-imcs-bridge-enob-distribution.png) |
| [INL and DNL Monte Carlo](testbench/simStaticMonteCarlo.m) | [Binary and bridge](figures/single-ended-conventional-static-monte-carlo.png) | — |

The INL and DNL comparison uses unit-capacitor mismatch levels of 0.25%, 0.5%, 0.75% and 1%. FFT and individual static tests also include 0%.

Run individual static tests with a [ramp](testbench/simRampHistogram.m), [sine wave](testbench/simSineHistogram.m), [DC bisection](testbench/simCodeTransition.m) or [selective codes](testbench/simSelectiveCode.m) (binary only).

Each test has a [configuration file](sim-config). To measure switching energy, set `p.measureSwitchingEnergy = true` in [configFFT.m](sim-config/configFFT.m).

Requires Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier’s Delta Sigma Toolbox. Parallel Monte Carlo runs also require Parallel Computing Toolbox.
