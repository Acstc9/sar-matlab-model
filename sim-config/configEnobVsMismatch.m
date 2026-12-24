function p = configEnobVsMismatch( varargin )
  p = createADCParameters( varargin{:} );
  p = configFFT( p );

  %% User settings
  p.mismatchStdValues = logspace( -4, -2, 10 );
  p.arraysPerMismatchLevel = 100;
  worstCaseStep = 0.0001;

  %% Derived parameters
  p.worstCaseMismatchValues = worstCaseStep : worstCaseStep : p.mismatchStdValues( end );
end
