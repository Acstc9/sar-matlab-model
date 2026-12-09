# SAR ADC MATLAB Model

A 12-bit SAR ADC model for studying capacitor mismatch in binary-weighted and bridge CDACs.

[Block diagram](figures/blockDiagram.drawio) · [INL, DNL and ENOB comparison](figures/static-linearity-enob-comparison.png)

## Run a test

Add `testbench`, `sim-config`, `models` and `function` with their subfolders to the MATLAB path. Choose the CDAC in [ADC settings](sim-config/private/createADCParameters.m). The default is a 6+6 bridge.

| Test | Run | Settings |
|---|---|---|
| FFT | [simFFT](testbench/simFFT.m) | [FFT](sim-config/configFFT.m) |
| Ramp histogram | [simRampHistogram](testbench/simRampHistogram.m) | [Ramp](sim-config/configRampHistogram.m) |
| Sine histogram | [simADC](testbench/simADC.m) | [Sine](sim-config/configSineHistogram.m) |
| DC transition search | [simCodeTransition](testbench/simCodeTransition.m) | [DC](sim-config/configCodeTransition.m) |

Requires MATLAB, Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier’s Delta Sigma Toolbox. Parallel Monte Carlo runs also use Parallel Computing Toolbox.

## Results

| Analysis | Binary | Bridge (6+6) |
|---|---|---|
| FFT spectrum | [Plot](figures/binary/adc-frequency-spectrum.png) | [Plot](figures/bridge/adc-frequency-spectrum.png) |
| [INL and DNL](function/plotting/plotStaticMethodComparison.m) | [Plot](figures/binary/inl-dnl-comparison.png) | [Plot](figures/bridge/inl-dnl-comparison.png) |
| [ENOB vs. mismatch](function/plotting/plotEnobVsMismatch.m) | [Plot](figures/binary/enob-vs-mismatch.png) | [Plot](figures/bridge/enob-vs-mismatch.png) |
| [Monte Carlo ENOB](function/plotting/plotEnobDistribution.m) | [Histogram](figures/binary/enob-distribution.png) | [Histogram](figures/bridge/enob-distribution.png) |

Run [plotStaticMonteCarlo](function/plotting/plotStaticMonteCarlo.m) to [compare binary (CBW) and bridge CDACs](figures/static-monte-carlo.png). Orange boxes show the middle 50% of CBW standard deviations across groups of 50 arrays. Whiskers span the 5th to 95th percentiles.

Both studies run 1,000 independent arrays per condition with `parfor`. Each array stays fixed throughout its record. The [static test](sim-config/configSineHistogram.m) converts 4,268,881 sine samples per array, then estimates transitions from cumulative code counts. Only capacitor mismatch varies.

Serial and parallel checks on identical arrays produced matching codes, INL, DNL and FFT results.
