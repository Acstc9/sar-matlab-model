function cdacOutputVolts = binaryCDAC( capacitorArray, inputVolts, samplingTopPlateVolts, bottomPlateVolts )
  sampledChargeFemtocoulombs = capacitorArray.totalCapacitanceFemtofarads * ( samplingTopPlateVolts - inputVolts );
  bottomPlateContributionFemtocoulombs = sum( capacitorArray.capacitanceFemtofarads .* bottomPlateVolts );
  cdacOutputVolts = ( sampledChargeFemtocoulombs + bottomPlateContributionFemtocoulombs ) / capacitorArray.totalCapacitanceFemtofarads;
end
