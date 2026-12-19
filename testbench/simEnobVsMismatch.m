function [medianEnobBits, msbHighEnobBits] = simEnobVsMismatch( p )
  arguments
    p = configEnobVsMismatch()
  end
  inputVoltageSamples = generateSineSamples( p );

  %% Random capacitor mismatch
  enobBits = nan( p.arraysPerMismatchLevel, numel( p.mismatchStdValues ) );

  for iLevel = 1 : numel( p.mismatchStdValues )
    p.mismatchStd = p.mismatchStdValues( iLevel );
    for iArray = 1 : p.arraysPerMismatchLevel
      capacitorArray = synthesizeCDAC( p );
      enobBits( iArray, iLevel ) = evaluateEnob( capacitorArray, p, inputVoltageSamples );
    end
  end
  medianEnobBits = median( enobBits, 1 );

  %% MSB high, all other capacitors low
  p.mismatchStd = 0;
  nominalArray = synthesizeCDAC( p );
  msbBranches = 1;
  if p.switchingScheme == "split"
    msbBranches = 1 : p.resolutionBits;
  end
  msbHighEnobBits = nan( size( p.worstCaseMismatchValues ) );

  for iLevel = 1 : numel( p.worstCaseMismatchValues )
    mismatch = p.worstCaseMismatchValues( iLevel );
    switch p.cdacType
      case "binary"
        capacitorArray.capacitanceFemtofarads = nominalArray.capacitanceFemtofarads * ( 1 - mismatch );
        capacitorArray.capacitanceFemtofarads( msbBranches ) = nominalArray.capacitanceFemtofarads( msbBranches ) * ( 1 + mismatch );
        capacitorArray.totalCapacitanceFemtofarads = sum( capacitorArray.capacitanceFemtofarads );
      case "bridge"
        capacitorArray.msbCapacitanceFemtofarads = nominalArray.msbCapacitanceFemtofarads * ( 1 - mismatch );
        capacitorArray.msbCapacitanceFemtofarads( 1 ) = nominalArray.msbCapacitanceFemtofarads( 1 ) * ( 1 + mismatch );
        capacitorArray.lsbCapacitanceFemtofarads = nominalArray.lsbCapacitanceFemtofarads * ( 1 - mismatch );
        capacitorArray.bridgeCapacitanceFemtofarads = nominalArray.bridgeCapacitanceFemtofarads * ( 1 - mismatch );
        capacitorArray.msbTotalCapacitanceFemtofarads = sum( capacitorArray.msbCapacitanceFemtofarads );
        capacitorArray.lsbTotalCapacitanceFemtofarads = sum( capacitorArray.lsbCapacitanceFemtofarads );
    end
    msbHighEnobBits( iLevel ) = evaluateEnob( capacitorArray, p, inputVoltageSamples );
  end

  plotEnobVsMismatch( medianEnobBits, msbHighEnobBits, p );
end

function enobBits = evaluateEnob( capacitorArray, p, inputVoltageSamples )
  binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
  outputVolts = idealDAC( binaryCodes, p );
  spectrum = processAdcDataFFT( outputVolts, p );
  enobBits = spectrum.enobBits;
end
