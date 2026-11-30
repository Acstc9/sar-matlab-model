p = createSimulationConfiguration();
clear outputVolts spectrum dnlLsb inlLsb inputVoltageSamples stimulus binaryCodes iSample
capacitorArray = synthesizeCDAC( p );
if p.testType == "transition"
  [dnlLsb, inlLsb] = codeTransitionTest( capacitorArray, p );
  drawINLDNL( dnlLsb, inlLsb, p );
  return
end

%% Convert and store one sample at a time
[inputVoltageSamples, stimulus] = generateSineSamples( p );
binaryCodes = nan( p.sampleCount, p.resolutionBits );
for iSample = 1 : p.sampleCount
  binaryCodes( iSample, : ) = cbwSarADC( capacitorArray, p, inputVoltageSamples( iSample ) );
end

%% Analyze and plot the selected test
switch p.testType
  case "fft"
    outputVolts = idealDAC( binaryCodes, p );
    spectrum = processAdcDataFFT( outputVolts, p );
    plotFrequencySpectrum( spectrum, p );
  case "static"
    [dnlLsb, inlLsb] = codeDensityTest( binaryCodes, p );
    drawINLDNL( dnlLsb, inlLsb, p );
end
