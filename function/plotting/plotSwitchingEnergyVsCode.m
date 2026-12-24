function plotSwitchingEnergyVsCode( outputCodes, energyByCodeFemtojoules, p )
  schemes = p.switchingScheme;
  energyPicojoules = energyByCodeFemtojoules / 1000;
  ink = [ 0.09, 0.12, 0.18 ];
  figure( 'Color', 'w', 'Position', [ 10, 10, 1040, 660 ] );
  colororder( [ 0, 0.16, 0.76; 0.87, 0.32, 0.04; 0, 0.56, 0.48; 0.48, 0.08, 0.55 ] );
  hold on;
  for iScheme = 1 : numel( schemes )
    p.switchingScheme = schemes( iScheme );
    [ ~, scheme ] = cdacLabel( p );
    curve = plot( outputCodes( :, iScheme ), energyPicojoules( :, iScheme ), 'LineWidth', p.lineWidthPoints, 'DisplayName', scheme );
    if p.switchingScheme == "imcs"
      curve.LineStyle = '--';
    end
  end

  set( gca, 'FontSize', 13, 'XColor', ink, 'YColor', ink, 'TickLength', [ 0, 0 ], 'GridAlpha', 0.13 );
  grid on;
  xlim( [ 0, p.codeCount - 1 ] );
  codeTicks = linspace( 0, p.codeCount, 9 );
  codeTicks( end ) = p.codeCount - 1;
  xticks( codeTicks );
  xlabel( 'Code', 'FontSize', 14, 'FontWeight', 'bold' );
  ylabel( 'Switching Energy (pJ)' );
  title( 'Switching Energy vs. Code', 'FontSize', 21, 'Color', ink );
  settings = sprintf( '%d-bit single-ended binary CDAC    |    V_{REF} = %.4g V    |    C_{u} = %.4g fF    |    %.3g%% mismatch', p.resolutionBits, p.vRef, p.unitCapacitanceFemtofarads, 100 * p.mismatchStd );
  subtitle( settings, 'FontSize', 14, 'Color', ink );
  legend( 'Location', 'northeast', 'FontSize', 13 );
end
