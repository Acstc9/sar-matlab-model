function cdacOutputVolts = binaryCDAC( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts )
  sampledChargeFemtocoulombs = capacitorArray.totalCapacitanceFemtofarads * ( samplingTopPlateVolts - samplingBottomPlateVolts );
  bottomPlateContributionFemtocoulombs = sum( capacitorArray.capacitanceFemtofarads .* bottomPlateVolts );
  cdacOutputVolts = ( sampledChargeFemtocoulombs + bottomPlateContributionFemtocoulombs ) / capacitorArray.totalCapacitanceFemtofarads;
end
