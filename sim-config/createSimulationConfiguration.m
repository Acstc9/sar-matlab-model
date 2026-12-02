function p = createSimulationConfiguration( cdacType, mismatchStd, testType, rampStepLsb )
  arguments
    cdacType = "bridge"
    mismatchStd = 0.01
    testType = "static"
    rampStepLsb = 0.01
  end

  p = createADCParameters( cdacType );
  switch testType
    case "fft"
      p = configFFT( p );
    case "static"
      p = configSineHistogram( p );
    case { "ramp", "compare" }
      p = configRampHistogram( p, rampStepLsb );
    case "transition"
      p = configCodeTransition( p );
  end
  p.testType = string( testType );
  p.mismatchStd = mismatchStd;
  p.mismatchLevels = mismatchStd;
end
