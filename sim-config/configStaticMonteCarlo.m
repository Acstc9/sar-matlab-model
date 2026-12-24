function p = configStaticMonteCarlo( p )
  arguments
    p = createADCParameters()
  end
  p = configSineHistogram( p );

  %% User settings
  p.staticMonteCarloRuns = 1000;
  p.arraysPerGroup = 50;
end
