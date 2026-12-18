function stepEnergyFemtojoules = calculateSwitchingEnergy( capacitorArray, p, bottomPlateVolts, bottomStepVolts, topStepVolts )
  switch p.cdacType
    case "binary"
      chargeChangeFemtocoulombs = capacitorArray.capacitanceFemtofarads .* ( bottomStepVolts - topStepVolts );
    case "bridge"
      msbCount = numel( capacitorArray.msbCapacitanceFemtofarads );
      msbBottomStepVolts = bottomStepVolts( 1 : msbCount );
      lsbBottomStepVolts = bottomStepVolts( msbCount + 1 : end );

      % Charge conservation at the floating LSB top node.
      lsbContribution = sum( capacitorArray.lsbCapacitanceFemtofarads .* lsbBottomStepVolts );
      bridgeContribution = capacitorArray.bridgeCapacitanceFemtofarads * topStepVolts;
      lsbTopStepVolts = ( lsbContribution + bridgeContribution ) / ( capacitorArray.lsbTotalCapacitanceFemtofarads + capacitorArray.bridgeCapacitanceFemtofarads );

      msbChargeChange = capacitorArray.msbCapacitanceFemtofarads .* ( msbBottomStepVolts - topStepVolts );
      lsbChargeChange = capacitorArray.lsbCapacitanceFemtofarads .* ( lsbBottomStepVolts - lsbTopStepVolts );
      chargeChangeFemtocoulombs = [ msbChargeChange, lsbChargeChange ];
  end
  stepEnergyFemtojoules = sum( bottomPlateVolts .* chargeChangeFemtocoulombs );
end
