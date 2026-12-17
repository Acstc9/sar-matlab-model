# SAR ADC MATLAB Model

A 12-bit SAR ADC model for studying capacitor mismatch in binary-weighted and bridge CDACs.

[Block diagram](figures/blockDiagram.drawio) · [INL, DNL and ENOB comparison](figures/static-linearity-enob-comparison.png)

## Run a test

In MATLAB, use **Set Path** to add `testbench`, `sim-config`, `adc-core-models`, `cdac-models` and `function` with its subfolders. Save the path once. Choose the CDAC in [ADC settings](sim-config/private/createADCParameters.m). The default is a 6+6 bridge.

| Test | Run | Settings |
|---|---|---|
| FFT | [simFFT](testbench/simFFT.m) | [FFT](sim-config/configFFT.m) |
| Ramp histogram | [simRampHistogram](testbench/simRampHistogram.m) | [Ramp](sim-config/configRampHistogram.m) |
| Sine histogram | [simSineHistogram](testbench/simSineHistogram.m) | [Sine](sim-config/configSineHistogram.m) |
| DC transition search | [simCodeTransition](testbench/simCodeTransition.m) | [DC](sim-config/configCodeTransition.m) |
| Selective codes (binary only) | [simSelectiveCode](testbench/simSelectiveCode.m) | [Selective](sim-config/configSelectiveCode.m) |
| Static method comparison | [simStaticMethodComparison](testbench/simStaticMethodComparison.m) | [Comparison](sim-config/configStaticMethodComparison.m) |
| ENOB vs. mismatch | [simEnobVsMismatch](testbench/simEnobVsMismatch.m) | [Sweep](sim-config/configEnobVsMismatch.m) |
| ENOB Monte Carlo | [simEnobMonteCarlo](testbench/simEnobMonteCarlo.m) | [ENOB](sim-config/configEnobMonteCarlo.m) |
| INL and DNL Monte Carlo | [simStaticMonteCarlo](testbench/simStaticMonteCarlo.m) | [Linearity](sim-config/configStaticMonteCarlo.m) |

The static comparison runs ramp, sine and DC on the same array at each mismatch level. Run `simStaticMethodComparison(configSelectiveCode())` to include [selective measurement](https://doi.org/10.1109/TEST.2005.1583979) on binary arrays. With a ±10 LSB margin, the 12-bit test uses 43,520 samples. Missing codes can still affect accuracy.

The ENOB sweep defaults to binary. Run `simEnobVsMismatch(configEnobVsMismatch("bridge"))` for the bridge.

Requires MATLAB, Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier’s Delta Sigma Toolbox. Parallel Monte Carlo runs also use Parallel Computing Toolbox.

## Results

| Analysis | Binary | Bridge (6+6) |
|---|---|---|
| FFT spectrum | [Plot](figures/binary/adc-frequency-spectrum.png) | [Plot](figures/bridge/adc-frequency-spectrum.png) |
| INL and DNL | [Four methods](figures/binary/inl-dnl-comparison.png) | [Three methods](figures/bridge/inl-dnl-comparison.png) |
| ENOB vs. mismatch | [Plot](figures/binary/enob-vs-mismatch.png) | [Plot](figures/bridge/enob-vs-mismatch.png) |
| Monte Carlo ENOB | [Histogram](figures/binary/enob-distribution.png) | [Histogram](figures/bridge/enob-distribution.png) |

The [static Monte Carlo plot](figures/static-monte-carlo.png) compares binary (CBW) and bridge CDACs. Orange boxes show the middle 50% of CBW standard deviations across groups of 50 arrays. Whiskers span the 5th to 95th percentiles.

Both studies run 1,000 independent arrays per condition with `parfor`. Each array stays fixed throughout its record. The [static test](sim-config/configSineHistogram.m) converts 4,268,881 sine samples per array, then estimates transitions from cumulative code counts. Only capacitor mismatch varies.

MATLAB R2026a reproduced all five 12-bit FFT spectra. Ramp and sine tests using `histcounts` reproduced DNL and INL exactly on matched records. The latest static Monte Carlo check used four 6-bit arrays per topology.

Selective calibration requires a transition within the ramp. It corrects each interval width before summing. Across five 12-bit mismatch levels, DNL and INL differed from the equivalent transition correction by less than 3e-11 LSB. The calibration edge matched DC bisection within half a ramp step at 4, 8, 12 and 16 bits.
