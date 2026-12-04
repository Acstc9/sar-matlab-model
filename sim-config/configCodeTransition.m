function p = configCodeTransition( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "transition";
  p.transitionToleranceLsb = 0.01;

  % Static Monte Carlo
  p.staticMonteCarloRuns = 1000;
  p.arraysPerGroup = 50;
end
