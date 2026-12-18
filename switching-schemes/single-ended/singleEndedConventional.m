function [bottomPlateVolts, samplingTopPlateVolts] = singleEndedConventional( binaryCode, iBit, p )
  samplingTopPlateVolts = 0;
  bottomPlateVolts = zeros( 1, p.resolutionBits + 1 );
  bottomPlateVolts( iBit ) = p.vRef;
  bottomPlateVolts( 1 : iBit - 1 ) = binaryCode( 1 : iBit - 1 ) * p.vRef;
end
