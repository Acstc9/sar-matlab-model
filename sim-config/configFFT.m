function p = configFFT( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "fft";
  p.sampleCount = 2 ^ 10;
  p.inputCycleCount = 61;
  p.spectrumMagnitudeLimitsDbfs = [ -120, 5 ];

  % ENOB versus mismatch sweep
  p.mismatchStdValues = [ 0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1 ];
  p.arraysPerMismatchLevel = 100;
  p.worstCaseMismatchValues = 0.0001 : 0.0001 : 0.1;

  % Monte Carlo
  p.monteCarloMismatchLevels = linspace( 0.001, 0.01, 5 );
  p.monteCarloRuns = 1000;
  p.enobBinWidth = 0.1;
end
