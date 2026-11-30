# SAR ADC MATLAB Model

Simulate a 12-bit SAR ADC with a binary or bridge capacitor DAC.

Add `sim-config`, `models`, `function` and `testbench` (including subfolders) to the MATLAB path.

Edit the **User settings** section of [createSimulationConfiguration.m](sim-config/createSimulationConfiguration.m), then run [simADC.m](testbench/simADC.m).

- The default, `testType = "static"`, runs the sine code-density test and plots DNL and endpoint-fit INL separately. The 12-bit test uses 4,268,881 samples. With 1% unit-capacitor mismatch, one bridge run gave peak absolute DNL of 1.81 LSB and INL of 3.83 LSB. Using the same random seed at 5% gave 8.99 and 19.09 LSB, respectively. With zero mismatch both were below 0.002 LSB.
- Set `testType = "transition"` to find each code boundary by bisecting the DC input interval to within 0.01 LSB. On the same 1% bridge array, the DC and histogram results differed by less than 0.009 LSB at every code.
- Set `testType = "fft"` for the frequency spectrum, SNDR and ENOB.
- Run [plotEnobVsMismatch.m](function/plotting/plotEnobVsMismatch.m) to compare binary DAC mismatch cases. The blue line connects 10 medians, each from 100 random arrays. At 1% unit-capacitor standard deviation the median was 11.69 bits. Setting the MSB 1% high and all other capacitors 1% low gave 7.05 bits.

Requires Communications Toolbox, Statistics and Machine Learning Toolbox, and Richard Schreier's Delta Sigma Toolbox.
