function p = configEnobMonteCarlo()
  p = configFFT();

  %% User settings
  p.monteCarloMismatchLevels = linspace( 0.001, 0.01, 5 );
  p.monteCarloRuns = 1000;
  p.enobBinWidth = 0.1;
end
