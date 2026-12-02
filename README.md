# SAR ADC MATLAB Model

Simulate a 12-bit SAR ADC with a binary-weighted or bridge CDAC. Add `testbench`, `sim-config`, `models` and `function` with their subfolders to the MATLAB path.

| Test | Click Run | Configuration |
|---|---|---|
| FFT spectrum | [simFFT.m](testbench/simFFT.m) | [configFFT.m](sim-config/configFFT.m) |
| Ramp histogram | [simRampHistogram.m](testbench/simRampHistogram.m) | [configRampHistogram.m](sim-config/configRampHistogram.m) |
| Sine code density | [simADC.m](testbench/simADC.m) | [configSineHistogram.m](sim-config/configSineHistogram.m) |
| DC bisection (halve the voltage interval around each transition) | [simCodeTransition.m](testbench/simCodeTransition.m) | [configCodeTransition.m](sim-config/configCodeTransition.m) |

[Shared ADC settings](sim-config/private/createADCParameters.m) select the CDAC (default 6+6 bridge) and unit-capacitor mismatch levels (0%, 0.2%, 0.5%, 1%, 2%). Each level draws a fresh array and holds it fixed throughout the record. FFT opens one spectrum per level and a single-column overview with one row per level and common frequency and magnitude scales. Each static test opens one figure with INL above DNL for every level. Workspace columns follow the configured levels. The last sampled record remains available.

| CDAC | Five-level FFT spectrum | ENOB vs. mismatch | Three-method INL and DNL |
|---|---|---|---|
| Binary-weighted | [Spectrum](figures/binary/adc-frequency-spectrum.png) | [Sweep](figures/binary/enob-vs-mismatch.png) | [Comparison](figures/binary/inl-dnl-comparison.png) |
| Bridge (6+6) | [Spectrum](figures/bridge/adc-frequency-spectrum.png) | [Sweep](figures/bridge/enob-vs-mismatch.png) | [Comparison](figures/bridge/inl-dnl-comparison.png) |

[Static linearity and ENOB table](figures/static-linearity-enob-comparison.png) · [Editable block diagram](figures/blockDiagram.drawio)

Each table row uses the same array for all four tests. The ENOB estimate is the ADC bit count minus the peak absolute ramp INL in LSB. Across the 15 cases, sine and DC differed from ramp by less than 0.017 LSB at every code for both INL and DNL. Run [plotStaticMethodComparison](function/plotting/plotStaticMethodComparison.m) for the three-method plots or [plotEnobVsMismatch](function/plotting/plotEnobVsMismatch.m) for the ENOB sweep.

Requires MATLAB, Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier's Delta Sigma Toolbox.
