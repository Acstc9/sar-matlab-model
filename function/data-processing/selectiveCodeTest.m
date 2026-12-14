function [dnlLsb, inlLsb] = selectiveCodeTest( binaryCodes, p )
  decimalCodes = bi2de( binaryCodes, 'left-msb' );
  codeCounts = accumarray( decimalCodes( 1 : p.measurementSampleCount ) + 1, 1, [ p.codeCount, 1 ] );

  %% Repeat each measured width at codes with the same bit changes
  widthsLsb = nan( p.codeCount - 2, 1 );
  for iBit = 1 : p.resolutionBits
    code = p.representativeCodes( iBit );
    widthsLsb( code : 2 ^ iBit : end ) = codeCounts( code + 1 ) / p.samplesPerLsb;
  end
  firstTransitionLsb = codeCounts( 1 ) / p.samplesPerLsb;
  transitionsLsb = cumsum( [ firstTransitionLsb; widthsLsb ] );

  %% Correct the accumulated drift using the final ramp
  calibrationCodes = decimalCodes( p.measurementSampleCount + 1 : end );
  firstCode = calibrationCodes( 1 );
  hits = nnz( calibrationCodes == firstCode );
  measuredEdgeLsb = p.calibrationStartLsb - 1 + hits / p.samplesPerLsb;
  errorLsb = measuredEdgeLsb - transitionsLsb( firstCode );
  transitionsLsb = transitionsLsb + ( 1 : p.codeCount - 1 )' * errorLsb / firstCode;
  transitionVolts = transitionsLsb * p.nominalLsbVolts;
  [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p );
end
