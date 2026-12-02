function p = configRampHistogram( p, rampStepLsb )
  arguments
    p = createADCParameters()
    rampStepLsb = 0.01
  end
  p.testType = "ramp";
  p.rampStepLsb = rampStepLsb;
  p.sampleCount = ceil( 2 ^ p.resolutionBits / p.rampStepLsb );
end
