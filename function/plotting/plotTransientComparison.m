function plotTransientComparison( transients, p )
  schemes = p.switchingScheme;
  trials = 1 : p.resolutionBits;
  edges = 0.5 : p.resolutionBits + 0.5;
  topVolts = vertcat( transients.cdacOutputVolts );
  centerVolts = p.vCM * ismember( schemes( : ), [ "mcs", "imcs" ] );
  deviationVolts = abs( topVolts - centerVolts );
  voltageSpan = max( 0.2 * p.vRef, 1.1 * max( deviationVolts, [], 'all' ) );

  blue = [ 0, 0.16, 0.76 ];
  ink = [ 0.09, 0.12, 0.18 ];
  figure( 'Color', 'w', 'Position', [ 10, 10, 1040, 1080 ] );
  layout = tiledlayout( numel( schemes ), 1, 'TileSpacing', 'compact', 'Padding', 'compact' );
  title( layout, 'CDAC Transient Waveforms', 'FontSize', 21, 'FontWeight', 'bold', 'Color', ink );
  settings = sprintf( '%d-bit single-ended binary CDAC    |    V_{in} = %.4g V    |    V_{REF} = %.4g V    |    C_{u} = %.4g fF    |    %.3g%% mismatch', p.resolutionBits, p.inputVolts, p.vRef, p.unitCapacitanceFemtofarads, 100 * p.mismatchStd );
  subtitle( layout, settings, 'FontSize', 14, 'Color', ink );

  for iScheme = 1 : numel( schemes )
    p.switchingScheme = schemes( iScheme );
    [ ~, scheme ] = cdacLabel( p );
    voltageAxis = nexttile;
    volts = topVolts( iScheme, : );
    stairs( edges, [ volts, volts( end ) ], 'Color', blue, 'LineWidth', p.lineWidthPoints );
    hold on;
    plot( trials, volts, 'o', 'MarkerSize', 5, 'Color', blue, 'MarkerFaceColor', blue );
    ylim( centerVolts( iScheme ) + [ -voltageSpan, voltageSpan ] );
    ylabel( 'Top-Plate Voltage (V)' );
    title( scheme, 'FontSize', 15, 'Color', ink );

    set( voltageAxis, 'XTick', trials, 'XLim', [ edges( 1 ), edges( end ) ], 'TickLength', [ 0, 0 ], 'FontSize', 12, 'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.11, 'XColor', ink, 'YColor', ink, 'Box', 'off' );
  end
  xlabel( layout, 'Bit Trial', 'FontSize', 14, 'FontWeight', 'bold' );
end
