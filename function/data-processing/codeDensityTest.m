function [dnlLsb, inlLsb] = codeDensityTest( binaryCodes, p )
  %% Count the occurrences of each output code
  decimalCodes = bi2de( binaryCodes, 'left-msb' );
  codeCount = 2 ^ p.resolutionBits;
  codeCounts = accumarray( decimalCodes + 1, 1, [ codeCount, 1 ] );

  %% Find the transition voltages from the cumulative histogram
  fractionBelowTransition = cumsum( codeCounts( 1 : end - 1 ) ) / numel( decimalCodes );
  if p.testType == "ramp"
    transitionVolts = p.vRef * fractionBelowTransition;
  else
    transitionVolts = p.vCM - ( p.vRef / 2 ) * cos( pi * fractionBelowTransition );
  end

  [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p );
end
