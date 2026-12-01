function plotEnobVsMismatch( cdacType )
  arguments
    cdacType = "binary"
  end
  p = createSimulationConfiguration( cdacType, 0, "fft" );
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
  msbHighEnobBits = nan( size( p.worstCaseMismatchValues ) );

  for iLevel = 1 : numel( p.worstCaseMismatchValues )
    mismatch = p.worstCaseMismatchValues( iLevel );
    switch p.cdacType
      case "binary"
        capacitorArray.capacitanceFemtofarads = nominalArray.capacitanceFemtofarads * ( 1 - mismatch );
        capacitorArray.capacitanceFemtofarads( 1 ) = nominalArray.capacitanceFemtofarads( 1 ) * ( 1 + mismatch );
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

  %% Plot both ENOB curves
  figure( 'Color', 'w', 'Position', [ 100, 100, 1000, 620 ] );
  semilogx( p.mismatchStdValues, medianEnobBits, 'b-', p.worstCaseMismatchValues, msbHighEnobBits, 'k--', 'LineWidth', p.lineWidthPoints );
  xlabel( 'Relative unit-capacitor mismatch' );
  ylabel( 'ENOB (bits)' );
  xlim tight;
  xtickformat( '%g' );
  set( gca, 'FontSize', 12 );
  grid on;
  legend( 'Random mismatch (median, \sigma(C)/C)', 'MSB high, others low (|\Delta C|/C)', 'Location', 'southwest' );
end

function enobBits = evaluateEnob( capacitorArray, p, inputVoltageSamples )
  binaryCodes = nan( p.sampleCount, p.resolutionBits );
  for iSample = 1 : p.sampleCount
    binaryCodes( iSample, : ) = cbwSarADC( capacitorArray, p, inputVoltageSamples( iSample ) );
  end
  outputVolts = idealDAC( binaryCodes, p );
  spectrum = processAdcDataFFT( outputVolts, p );
  enobBits = spectrum.enobBits;
end
