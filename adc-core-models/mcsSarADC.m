function [binaryCode, switchingEnergyFemtojoules, transient] = mcsSarADC( capacitorArray, p, inputVolts )
  binaryCode = nan( 1, p.resolutionBits );
  samplingBottomPlateVolts = p.vCM;
  samplingTopPlateVolts = inputVolts;
  comparatorReferenceVolts = p.vCM - p.comparatorReferenceShiftVolts;

  switch p.cdacType
    case "binary"
      cdac = @binaryCDAC;
    case "bridge"
      cdac = @bridgeCDAC;
  end

  previousBottomPlateVolts = samplingBottomPlateVolts;
  previousTopPlateVolts = samplingTopPlateVolts;
  switchingEnergyFemtojoules = 0;
  bottomPlateVolts = p.vCM * ones( 1, p.resolutionBits );

  if nargout > 2
    transient.cdacOutputVolts = nan( 1, p.resolutionBits );
    transient.stepEnergyFemtojoules = nan( 1, p.resolutionBits );
  end

  for iBit = 1 : p.resolutionBits
    bottomPlateVolts( 1 : iBit - 1 ) = ( 1 - binaryCode( 1 : iBit - 1 ) ) * p.vRef;
    if iBit == 1
      cdacOutputVolts = inputVolts;
    else
      cdacOutputVolts = cdac( capacitorArray, samplingBottomPlateVolts, samplingTopPlateVolts, bottomPlateVolts );
    end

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

    binaryCode( iBit ) = comparator( cdacOutputVolts, comparatorReferenceVolts, p );
  end
end
