# SAR ADC MATLAB Model

A 12-bit [single-ended SAR ADC](adc-core-models/singleEndedSarADC.m) model for studying capacitor mismatch in binary-weighted and bridge CDACs.

[INL, DNL and ENOB comparison](figures/static-linearity-enob-comparison.png) · [Switching energy comparison](figures/single-ended/switching-energy-comparison.png) · [Block diagram template](figures/blockDiagram.drawio)

## Run a test

In MATLAB, use **Set Path** to add `testbench`, `sim-config`, `adc-core-models`, `switching-schemes/single-ended`, `cdac-models` and `function` with its subfolders. Save the path once.

[ADC settings](sim-config/private/createADCParameters.m) default to a 6+6 bridge with [conventional switching](switching-schemes/single-ended/singleEndedConventional.m). For [split-capacitor switching](switching-schemes/single-ended/singleEndedSplitCapacitor.m), set `cdacType = "binary"` and `p.switchingScheme = "split"`. [synthesizeCDAC](function/synthesizeCDAC.m) splits the MSB before applying independent branch mismatch.

Both [MCS](switching-schemes/single-ended/singleEndedMCS.m) (`"mcs"`, top-plate sampling) and [IMCS](switching-schemes/single-ended/singleEndedIMCS.m) (`"imcs"`, bottom-plate sampling) start with all bottoms at VCM. A 12-bit converter then uses 11 binary weights or 5+6 bridge weights.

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

The FFT and static tests use 0%, 0.25%, 0.5%, 0.75% and 1% unit-capacitor mismatch. The static comparison uses the same array for ramp, sine and DC at each level. Run `simStaticMethodComparison(configSelectiveCode())` to include [selective measurement](https://doi.org/10.1109/TEST.2005.1583979) on binary arrays. With a ±10 LSB margin, the 12-bit test uses 45,312 samples for split switching and 43,520 otherwise. Missing codes can still affect accuracy.

For [switching energy](function/calculateSwitchingEnergy.m), set `p.measureSwitchingEnergy = true` in `configFFT` and run `simFFT`. The workspace variable `meanSwitchingEnergyFemtojoules` gives the mean fJ per conversion at each level. It counts net energy from ideal VREF and VCM from sampling release through the last trial, excluding reset, acquisition, comparator and logic. The table compares IMCS with conventional switching using one array per scheme, CDAC and mismatch level.

The ENOB sweep covers 0.01% to 1% on a log axis. It defaults to binary. Run `simEnobVsMismatch(configEnobVsMismatch("bridge"))` for the bridge.

Requires MATLAB, Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier’s Delta Sigma Toolbox. Parallel Monte Carlo runs also use Parallel Computing Toolbox.

## Results

| Switching | CDAC | Spectrum | INL and DNL | ENOB vs. mismatch | ENOB Monte Carlo |
|---|---|---|---|---|---|
| Conventional | Binary | [FFT](figures/single-ended/conventional/binary/adc-frequency-spectrum.png) | [Four methods](figures/single-ended/conventional/binary/inl-dnl-comparison.png) | [Sweep](figures/single-ended/conventional/binary/enob-vs-mismatch.png) | [Distribution](figures/single-ended/conventional/binary/enob-distribution.png) |
| Conventional | Bridge 6+6 | [FFT](figures/single-ended/conventional/bridge/adc-frequency-spectrum.png) | [Three methods](figures/single-ended/conventional/bridge/inl-dnl-comparison.png) | [Sweep](figures/single-ended/conventional/bridge/enob-vs-mismatch.png) | [Distribution](figures/single-ended/conventional/bridge/enob-distribution.png) |
| IMCS | Binary | [FFT](figures/single-ended/imcs/binary/adc-frequency-spectrum.png) | [Four methods](figures/single-ended/imcs/binary/inl-dnl-comparison.png) | [Sweep](figures/single-ended/imcs/binary/enob-vs-mismatch.png) | [Distribution](figures/single-ended/imcs/binary/enob-distribution.png) |
| IMCS | Bridge 1 direct + 5+6 | [FFT](figures/single-ended/imcs/bridge/adc-frequency-spectrum.png) | [Three methods](figures/single-ended/imcs/bridge/inl-dnl-comparison.png) | [Sweep](figures/single-ended/imcs/bridge/enob-vs-mismatch.png) | [Distribution](figures/single-ended/imcs/bridge/enob-distribution.png) |

Each summary row uses one array for all static methods and the FFT. The estimate uses `12 − max(abs(INL))`. The FFT column gives simulated ENOB. Each ENOB histogram uses 1,000 independent arrays at one of five levels from 0.1% to 1%.

The [static Monte Carlo plot](figures/single-ended/conventional/static-monte-carlo.png) covers conventional switching only. It uses 1,000 arrays per CDAC and 4,268,881 sine samples per array. Orange boxes show the middle 50% of binary standard deviations across groups of 50 arrays. Whiskers span the 5th to 95th percentiles.

For a two-column static comparison, set `p.switchingScheme = ["conventional", "imcs"]` on the output of `configStaticMonteCarlo()` and run `simStaticMonteCarlo(p)`. The layout was checked with saved data. The full two-scheme run is pending.

## Verification

In MATLAB R2026a, ideal MCS and IMCS reached all 4,096 output codes and 11.9544 bits of ENOB. They gave identical codes on 15 matched arrays. The model excludes top-plate parasitics and switch charge injection.

Ideal 12-bit split and conventional binary arrays agreed on both sides of all 4,095 transitions. With 10 fF units, 1 V reference and equal code weighting, their mean switching energies were 17.062 and 27.297 pJ per conversion, respectively. Split Monte Carlo checks used reduced run counts.

For the 30 summary rows, a temporary compiled SAR loop processed the full ramp and sine records. Its output matched the MATLAB core at all 491,344 checked samples bordering observed transitions and record limits.

Switching energy passed 2,310 independent charge checks. Enabling it preserved all output bits and FFT results across 30 records.

Selective calibration requires a transition within the ramp. It corrects each interval width before summing. Across five 12-bit mismatch levels, DNL and INL differed from the equivalent transition correction by less than 3e-11 LSB. The calibration edge matched DC bisection within half a ramp step at 4, 8, 12 and 16 bits.
