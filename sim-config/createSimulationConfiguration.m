function p = createSimulationConfiguration( cdacType, mismatchStd, testType, rampStepLsb )
  %% User settings
  arguments
    cdacType = "bridge"
    mismatchStd = 0.01
    testType = "static"
    rampStepLsb = 0.01
  end
  p.cdacType = cdacType;
  p.mismatchStd = mismatchStd;
  p.testType = testType;

  % ADC and sampling clock
  p.msbBitCount = 6;
  p.lsbBitCount = 6;
  p.resolutionBits = p.msbBitCount + p.lsbBitCount;
  p.vRef = 1;
  p.vCM = p.vRef / 2;
  p.comparatorReferenceShiftVolts = ( p.vRef / 2 ^ p.resolutionBits ) / 2;
  p.unitCapacitanceFemtofarads = 10;
  p.sampleRateHz = 1e6;

  switch p.testType
    case "fft"
      p.sampleCount = 2 ^ 10;
      p.inputCycleCount = 61;
      p.spectrumMagnitudeLimitsDbfs = [ -120, 5 ];

    case "static"
      p.dnlToleranceLsb = 0.1;
      p.dnlConfidenceLevel = 0.99;
      p.staticToneFractionOfNyquist = 0.5;

      % Set the sample count and choose a coprime cycle count for the static DNL test
      normalCutoff = norminv( ( 1 + p.dnlConfidenceLevel ) / 2 );
      minimumSampleCount = pi * 2 ^ ( p.resolutionBits - 1 ) * ( normalCutoff / p.dnlToleranceLsb ) ^ 2;
      p.sampleCount = ceil( minimumSampleCount );

      targetCycles = p.sampleCount * p.staticToneFractionOfNyquist / 2;
      candidateCycles = 1 : ceil( p.sampleCount / 2 ) - 1;
      coprimeCycles = candidateCycles( gcd( candidateCycles, p.sampleCount ) == 1 );
      [ ~, iClosest ] = min( abs( coprimeCycles - targetCycles ) );
      p.inputCycleCount = coprimeCycles( iClosest );

    case "transition"
      p.transitionToleranceLsb = 0.01;

    case "ramp"
      p.rampStepLsb = rampStepLsb;
      p.sampleCount = ceil( 2 ^ p.resolutionBits / p.rampStepLsb );

    case "compare"
      p.rampStepLsb = rampStepLsb;
  end

  % ENOB versus mismatch sweep
  p.mismatchStdValues = [ 0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1 ];
  p.arraysPerMismatchLevel = 100;
  p.worstCaseMismatchValues = 0.0001 : 0.0001 : 0.1;

  % Plot appearance
  p.lineWidthPoints = 2.5;
end
