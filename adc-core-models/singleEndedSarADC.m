function [binaryCode, switchingEnergyFemtojoules] = singleEndedSarADC( capacitorArray, p, inputVolts )
  binaryCode = nan( 1, p.resolutionBits );

  for iBit = 1 : p.resolutionBits
    switch p.switchingScheme
      case "conventional"
        [bottomPlateVolts, samplingTopPlateVolts] = singleEndedConventional( binaryCode, iBit, p );
      case "imcs"
        [bottomPlateVolts, samplingTopPlateVolts] = singleEndedIMCS( binaryCode, iBit, p );
    end

    switch p.cdacType
      case "binary"
        cdacOutputVolts = binaryCDAC( capacitorArray, inputVolts, samplingTopPlateVolts, bottomPlateVolts );
      case "bridge"
        cdacOutputVolts = bridgeCDAC( capacitorArray, inputVolts, samplingTopPlateVolts, bottomPlateVolts );
    end

    if nargout > 1
      if iBit == 1
        previousBottomPlateVolts = inputVolts;
        previousTopPlateVolts = samplingTopPlateVolts;
        switchingEnergyFemtojoules = 0;
      end
      bottomStepVolts = bottomPlateVolts - previousBottomPlateVolts;
      topStepVolts = cdacOutputVolts - previousTopPlateVolts;
      stepEnergyFemtojoules = calculateSwitchingEnergy( capacitorArray, p, bottomPlateVolts, bottomStepVolts, topStepVolts );
      switchingEnergyFemtojoules = switchingEnergyFemtojoules + stepEnergyFemtojoules;
      previousBottomPlateVolts = bottomPlateVolts;
      previousTopPlateVolts = cdacOutputVolts;
    end

    comparatorReferenceVolts = samplingTopPlateVolts + p.comparatorReferenceShiftVolts;
    binaryCode( iBit ) = comparatorReferenceVolts >= cdacOutputVolts;
  end
end
