function [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p )
  codeCount = 2 ^ p.resolutionBits;
  nominalLsbVolts = p.vRef / codeCount;
  dnlLsb = diff( transitionVolts ) / nominalLsbVolts - 1;

  endpointLsbVolts = ( transitionVolts( end ) - transitionVolts( 1 ) ) / ( codeCount - 2 );
  referenceVolts = transitionVolts( 1 ) + ( 0 : codeCount - 2 )' * endpointLsbVolts;
  inlLsb = ( transitionVolts - referenceVolts ) / endpointLsbVolts;
end
