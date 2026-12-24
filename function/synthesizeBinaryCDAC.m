function capacitorArray = synthesizeBinaryCDAC( p, switchedBitCount )
  %% Binary-weighted branches followed by one unit dummy
  bitExponents = [ ( switchedBitCount - 1 ) : -1 : 0, 0 ];
  capacitorWeights = 2 .^ bitExponents;
  if p.switchingScheme == "split"
    % Replace the MSB with a second set of the lower weights before drawing mismatch.
    capacitorWeights = [ capacitorWeights( 2 : end ), capacitorWeights( 2 : end ) ];
  end
  capacitorWeights = normrnd( capacitorWeights, p.mismatchStd .* sqrt( capacitorWeights ) );
  capacitorArray.capacitanceFemtofarads = p.unitCapacitanceFemtofarads * capacitorWeights;
  capacitorArray.totalCapacitanceFemtofarads = sum( capacitorArray.capacitanceFemtofarads );
end
