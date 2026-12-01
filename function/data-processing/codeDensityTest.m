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

  %% Measure the widths of interior codes 1 through codeCount - 2
  nominalLsbVolts = p.vRef / codeCount;
  dnlLsb = diff( transitionVolts ) / nominalLsbVolts - 1;

  %% Measure INL from the line through the first and last transitions
  endpointLsbVolts = ( transitionVolts( end ) - transitionVolts( 1 ) ) / ( codeCount - 2 );
  referenceVolts = transitionVolts( 1 ) + ( 0 : codeCount - 2 )' * endpointLsbVolts;
  inlLsb = ( transitionVolts - referenceVolts ) / endpointLsbVolts;
end
