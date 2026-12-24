function [binaryCode, switchingEnergyFemtojoules, transient] = splitCapacitorSarADC( capacitorArray, p, inputVolts )
  binaryCode = nan( 1, p.resolutionBits );
  samplingBottomPlateVolts = inputVolts;
  samplingTopPlateVolts = 0;
  comparatorReferenceVolts = samplingTopPlateVolts + p.comparatorReferenceShiftVolts;

  previousBottomPlateVolts = samplingBottomPlateVolts;
  previousTopPlateVolts = samplingTopPlateVolts;
  switchingEnergyFemtojoules = 0;
  msbBottomPlateVolts = p.vRef * ones( 1, p.resolutionBits );
  originalBottomPlateVolts = zeros( 1, p.resolutionBits );

  if nargout > 2
    transient.cdacOutputVolts = nan( 1, p.resolutionBits );
    transient.stepEnergyFemtojoules = nan( 1, p.resolutionBits );
  end

  for iBit = 1 : p.resolutionBits
    decidedVolts = binaryCode( 1 : iBit - 1 ) * p.vRef;
    msbBottomPlateVolts( 1 : iBit - 1 ) = decidedVolts;
    originalBottomPlateVolts( 1 : iBit - 1 ) = decidedVolts;
    bottomPlateVolts = [ msbBottomPlateVolts, originalBottomPlateVolts ];
    cdacOutputVolts = binaryCDAC( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts );

    if nargout > 1
      bottomStepVolts = bottomPlateVolts - previousBottomPlateVolts;
      topStepVolts = cdacOutputVolts - previousTopPlateVolts;
      stepEnergyFemtojoules = calculateSwitchingEnergy( capacitorArray, p, bottomPlateVolts, bottomStepVolts, topStepVolts );
      switchingEnergyFemtojoules = switchingEnergyFemtojoules + stepEnergyFemtojoules;
      previousBottomPlateVolts = bottomPlateVolts;
      previousTopPlateVolts = cdacOutputVolts;
      if nargout > 2
        transient.cdacOutputVolts( iBit ) = cdacOutputVolts;
        transient.stepEnergyFemtojoules( iBit ) = stepEnergyFemtojoules;
      end
    end

    binaryCode( iBit ) = comparator( comparatorReferenceVolts, cdacOutputVolts, p );
  end
end
