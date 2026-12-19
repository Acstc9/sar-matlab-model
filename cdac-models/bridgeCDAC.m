function cdacOutputVolts = bridgeCDAC( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts )
  msbSampledChargeFemtocoulombs = capacitorArray.msbTotalCapacitanceFemtofarads * ( samplingTopPlateVolts - samplingBottomPlateVolts );
  lsbSampledChargeFemtocoulombs = capacitorArray.lsbTotalCapacitanceFemtofarads * ( samplingTopPlateVolts - samplingBottomPlateVolts );

  msbBitCount = numel( capacitorArray.msbCapacitanceFemtofarads );
  msbBottomPlateVolts = bottomPlateVolts( 1 : msbBitCount );
  lsbBottomPlateVolts = bottomPlateVolts( msbBitCount + 1 : end );

  msbBottomPlateContributionFemtocoulombs = sum( capacitorArray.msbCapacitanceFemtofarads .* msbBottomPlateVolts );
  lsbBottomPlateContributionFemtocoulombs = sum( capacitorArray.lsbCapacitanceFemtofarads .* lsbBottomPlateVolts );

  msbChargeTermFemtocoulombs = msbSampledChargeFemtocoulombs + msbBottomPlateContributionFemtocoulombs;
  lsbChargeTermFemtocoulombs = lsbSampledChargeFemtocoulombs + lsbBottomPlateContributionFemtocoulombs;

  effectiveCapacitanceFemtofarads = capacitorArray.msbTotalCapacitanceFemtofarads + capacitorArray.bridgeCapacitanceFemtofarads * capacitorArray.lsbTotalCapacitanceFemtofarads / ( capacitorArray.lsbTotalCapacitanceFemtofarads + capacitorArray.bridgeCapacitanceFemtofarads );
  cdacOutputVolts = ( msbChargeTermFemtocoulombs + capacitorArray.bridgeCapacitanceFemtofarads * lsbChargeTermFemtocoulombs / ( capacitorArray.lsbTotalCapacitanceFemtofarads + capacitorArray.bridgeCapacitanceFemtofarads ) ) / effectiveCapacitanceFemtofarads;
end
