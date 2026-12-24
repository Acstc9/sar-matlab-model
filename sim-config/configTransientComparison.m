function p = configTransientComparison()
  p = configTransient( createADCParameters( "binary" ) );

  %% User settings
  p.switchingScheme = [ "conventional", "split", "mcs", "imcs" ];
  p.mismatchStd = 0;

  %% Derived parameters
  p.sampleCount = p.codeCount;
end
