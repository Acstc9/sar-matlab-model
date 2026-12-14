function [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p )
  dnlLsb = diff( transitionVolts ) / p.nominalLsbVolts - 1;

  endpointLsbVolts = ( transitionVolts( end ) - transitionVolts( 1 ) ) / ( p.codeCount - 2 );
  referenceVolts = transitionVolts( 1 ) + ( 0 : p.codeCount - 2 )' * endpointLsbVolts;
  inlLsb = ( transitionVolts - referenceVolts ) / endpointLsbVolts;
end
