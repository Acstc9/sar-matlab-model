function p = configStaticMonteCarlo( p )
  arguments
    p = createADCParameters()
  end
  p = configSineHistogram( p );
  p.staticMonteCarloRuns = 1000;
  p.arraysPerGroup = 50;
end
