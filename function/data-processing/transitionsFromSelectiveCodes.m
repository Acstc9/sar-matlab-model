function transitionVolts = transitionsFromSelectiveCodes( binaryCodes, p )
  decimalCodes = bi2de( binaryCodes, 'left-msb' );
  measurementCodes = decimalCodes( 1 : p.measurementSampleCount );
  codeCounts = histcounts( measurementCodes, 0 : p.codeCount )';

  %% Repeat each measured width at codes with the same bit changes
  widthsLsb = nan( p.codeCount - 2, 1 );
  for iGroup = 1 : numel( p.representativeCodes )
    code = p.representativeCodes( iGroup );
    widthsLsb( code : p.codeStrides( iGroup ) : end ) = codeCounts( code + 1 ) / p.samplesPerLsb;
  end
  if p.switchingScheme == "mcs" || p.switchingScheme == "imcs"
    % Each even MCS or IMCS transition bisects its neighbors when no codes are missing.
    widthsLsb( 2 : 2 : end ) = widthsLsb( 1 : 2 : end );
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
end
