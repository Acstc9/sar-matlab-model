function [bottomPlateVolts, samplingTopPlateVolts] = singleEndedIMCS( binaryCode, iBit, p )
  samplingTopPlateVolts = p.vCM;
  bottomPlateVolts = p.vCM * ones( 1, p.resolutionBits );
  bottomPlateVolts( 1 : iBit - 1 ) = binaryCode( 1 : iBit - 1 ) * p.vRef;
end
