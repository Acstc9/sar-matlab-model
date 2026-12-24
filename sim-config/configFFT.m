function p = configFFT( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "fft";

  %% User settings
  p.sampleCount = 2 ^ 10;
  p.inputFrequencyHz = [];
  p.comparatorNoiseStdVolts = p.nominalLsbVolts / 6;
  p.measureSwitchingEnergy = false;
  p.spectrumMagnitudeLimitsDbfs = [ -120, 5 ];

  %% Derived parameters
  if isempty( p.inputFrequencyHz )
    candidateCycles = 3 : p.sampleCount / 2 - 2;
    coprimeCycles = candidateCycles( gcd( candidateCycles, p.sampleCount ) == 1 );
    p.inputCycleCount = coprimeCycles( randi( numel( coprimeCycles ) ) );
  else
    p.inputCycleCount = p.inputFrequencyHz * p.sampleCount / p.sampleRateHz;
  end
end
