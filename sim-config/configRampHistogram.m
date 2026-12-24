function p = configRampHistogram( p, rampStepLsb )
  %% User settings
  arguments
    p = createADCParameters()
    rampStepLsb = 0.01
  end
  p.rampStepLsb = rampStepLsb;

  %% Derived parameters
  p.testType = "ramp";
  p.sampleCount = ceil( p.codeCount / p.rampStepLsb );
end
