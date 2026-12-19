function [bottomPlateVolts, samplingTopPlateVolts] = singleEndedSplitCapacitor( binaryCode, iBit, p )
  samplingTopPlateVolts = 0;
  msbBottomPlateVolts = p.vRef * ones( 1, p.resolutionBits );
  originalBottomPlateVolts = zeros( 1, p.resolutionBits );
  decidedVolts = binaryCode( 1 : iBit - 1 ) * p.vRef;
  msbBottomPlateVolts( 1 : iBit - 1 ) = decidedVolts;
  originalBottomPlateVolts( 1 : iBit - 1 ) = decidedVolts;
  bottomPlateVolts = [ msbBottomPlateVolts, originalBottomPlateVolts ];
end
