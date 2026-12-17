function [dnlLsb, inlLsb] = selectiveCodeTest( binaryCodes, p )
  decimalCodes = bi2de( binaryCodes, 'left-msb' );
  measurementCodes = decimalCodes( 1 : p.measurementSampleCount );
  codeCounts = histcounts( measurementCodes, 0 : p.codeCount )';

  %% Repeat each measured width at codes with the same bit changes
  widthsLsb = nan( p.codeCount - 2, 1 );
  for iBit = 1 : p.resolutionBits
    code = p.representativeCodes( iBit );
    widthsLsb( code : 2 ^ iBit : end ) = codeCounts( code + 1 ) / p.samplesPerLsb;
  end
  firstTransitionLsb = codeCounts( 1 ) / p.samplesPerLsb;
  intervalWidthsLsb = [ firstTransitionLsb; widthsLsb ];

  %% Correct the accumulated drift using the final ramp
  calibrationCodes = decimalCodes( p.measurementSampleCount + 1 : end );
  transitionIndex = find( diff( calibrationCodes ), 1 );
  transitionCode = calibrationCodes( transitionIndex + 1 );
  measuredEdgeLsb = p.calibrationStartLsb + transitionIndex / p.samplesPerLsb;
  predictedEdgeLsb = sum( intervalWidthsLsb( 1 : transitionCode ) );
  errorLsb = measuredEdgeLsb - predictedEdgeLsb;
  intervalWidthsLsb = intervalWidthsLsb + errorLsb / transitionCode;
  transitionsLsb = cumsum( intervalWidthsLsb );
  transitionVolts = transitionsLsb * p.nominalLsbVolts;
  [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p );
end
