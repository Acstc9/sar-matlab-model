function transitionVolts = cdacTransitions( capacitorArray, p, codeBits )
  % At zero input, each bit contributes a fixed voltage in either linear CDAC.
  if p.cdacType == "binary"
    cdac = @binaryCDAC;
  else
    cdac = @bridgeCDAC;
  end
  switches = eye( p.resolutionBits );
  bitVolts = nan( p.resolutionBits, 1 );
  for iBit = 1 : p.resolutionBits
    bitVolts( iBit ) = cdac( capacitorArray, p, 0, switches( iBit, : ) );
  end
  trialVolts = codeBits * bitVolts - p.comparatorReferenceShiftVolts;

  % Each SAR decision splits its parent's input interval. A skipped code has zero width.
  codeCount = 2 ^ p.resolutionBits;
  edges = nan( codeCount + 1, 1 );
  edges( 1 ) = 0;
  edges( end ) = p.vRef;
  for iBit = 1 : p.resolutionBits
    step = 2 ^ ( p.resolutionBits - iBit );
    codes = step : 2 * step : codeCount - 1;
    lower = edges( codes + 1 - step );
    upper = edges( codes + 1 + step );
    edges( codes + 1 ) = min( max( trialVolts( codes ), lower ), upper );
  end
  transitionVolts = edges( 2 : end - 1 );
end
