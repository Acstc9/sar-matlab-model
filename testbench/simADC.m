p = createSimulationConfiguration();
clear outputVolts spectrum dnlLsb inlLsb inputVoltageSamples stimulus binaryCodes iSample
capacitorArray = synthesizeCDAC( p );
testTypes = string( p.testType );
if p.testType == "compare"
  testTypes = [ "ramp", "static", "transition" ];
end

if p.testType ~= "fft"
  codeCount = 2 ^ p.resolutionBits;
  dnlLsb = nan( codeCount - 2, numel( testTypes ) );
  inlLsb = nan( codeCount - 1, numel( testTypes ) );
end

for iTest = 1 : numel( testTypes )
  testConfig = p;
  if p.testType == "compare"
    testConfig = createSimulationConfiguration( p.cdacType, p.mismatchStd, testTypes( iTest ), p.rampStepLsb );
  end

  if testConfig.testType == "transition"
    [dnlLsb( :, iTest ), inlLsb( :, iTest )] = codeTransitionTest( capacitorArray, testConfig );
    continue
  end
  if testConfig.testType == "ramp"
    [inputVoltageSamples, stimulus] = generateRampSamples( testConfig );
  else
    [inputVoltageSamples, stimulus] = generateSineSamples( testConfig );
  end

  %% Convert and store one sample at a time
  binaryCodes = nan( testConfig.sampleCount, p.resolutionBits );
  for iSample = 1 : testConfig.sampleCount
    binaryCodes( iSample, : ) = cbwSarADC( capacitorArray, p, inputVoltageSamples( iSample ) );
  end
  if testConfig.testType == "fft"
    outputVolts = idealDAC( binaryCodes, p );
    spectrum = processAdcDataFFT( outputVolts, p );
    plotFrequencySpectrum( spectrum, p );
    return
  end
  [dnlLsb( :, iTest ), inlLsb( :, iTest )] = codeDensityTest( binaryCodes, testConfig );
end
drawINLDNL( dnlLsb, inlLsb, p );
