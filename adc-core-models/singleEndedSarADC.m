function [binaryCode, switchingEnergyFemtojoules] = singleEndedSarADC( capacitorArray, p, inputVolts )
  binaryCode = nan( 1, p.resolutionBits );
  topPlateSampling = p.switchingScheme == "mcs";

  for iBit = 1 : p.resolutionBits
    switch p.switchingScheme
      case "conventional"
        [bottomPlateVolts, samplingTopPlateVolts] = singleEndedConventional( binaryCode, iBit, p );
        samplingBottomPlateVolts = inputVolts;
      case "split"
        [bottomPlateVolts, samplingTopPlateVolts] = singleEndedSplitCapacitor( binaryCode, iBit, p );
        samplingBottomPlateVolts = inputVolts;
      case "mcs"
        [bottomPlateVolts, samplingBottomPlateVolts] = singleEndedMCS( binaryCode, iBit, p );
        samplingTopPlateVolts = inputVolts;
      case "imcs"
        [bottomPlateVolts, samplingTopPlateVolts] = singleEndedIMCS( binaryCode, iBit, p );
        samplingBottomPlateVolts = inputVolts;
    end

    if topPlateSampling && iBit == 1
      cdacOutputVolts = inputVolts;
    else
      switch p.cdacType
        case "binary"
          cdacOutputVolts = binaryCDAC( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts );
        case "bridge"
          cdacOutputVolts = bridgeCDAC( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts );
      end
    end

    if nargout > 1
      if iBit == 1
        previousBottomPlateVolts = samplingBottomPlateVolts;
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

    if topPlateSampling
      comparatorReferenceVolts = p.vCM - p.comparatorReferenceShiftVolts;
      binaryCode( iBit ) = cdacOutputVolts >= comparatorReferenceVolts;
    else
      comparatorReferenceVolts = samplingTopPlateVolts + p.comparatorReferenceShiftVolts;
      binaryCode( iBit ) = comparatorReferenceVolts >= cdacOutputVolts;
    end
  end
end
