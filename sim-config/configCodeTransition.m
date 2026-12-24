function p = configCodeTransition( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "transition";

  %% User settings
  p.transitionToleranceLsb = 0.01;
end
