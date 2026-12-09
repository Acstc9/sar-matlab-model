function p = configCodeTransition( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "transition";
  p.transitionToleranceLsb = 0.01;
end
