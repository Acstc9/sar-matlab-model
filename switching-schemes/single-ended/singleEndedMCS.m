function [bottomPlateVolts, samplingBottomPlateVolts] = singleEndedMCS( binaryCode, iBit, p )
  samplingBottomPlateVolts = p.vCM;
  bottomPlateVolts = p.vCM * ones( 1, p.resolutionBits );
  bottomPlateVolts( 1 : iBit - 1 ) = ( 1 - binaryCode( 1 : iBit - 1 ) ) * p.vRef;
end
