function plotTransientComparison( transients, switchingEnergyFemtojoules, p )
  schemes = p.switchingScheme;
  trials = 1 : p.resolutionBits;
  edges = 0.5 : p.resolutionBits + 0.5;
  topVolts = vertcat( transients.cdacOutputVolts );
  centerVolts = p.vCM * ismember( schemes( : ), [ "mcs", "imcs" ] );
  deviationVolts = abs( topVolts - centerVolts );
  voltageSpan = max( 0.2 * p.vRef, 1.1 * max( deviationVolts, [], 'all' ) );
  energyPicojoules = vertcat( transients.stepEnergyFemtojoules ) / 1000;
  peakEnergy = max( energyPicojoules, [], 'all' );
  minimumEnergy = min( energyPicojoules, [], 'all' );
  energyLimits = 1.15 * [ min( 0, minimumEnergy ), peakEnergy ];

  blue = [ 0, 0.16, 0.76 ];
  ink = [ 0.09, 0.12, 0.18 ];
  figure( 'Color', 'w', 'Position', [ 10, 10, 1280, 1060 ] );
  layout = tiledlayout( numel( schemes ), 2, 'TileSpacing', 'compact', 'Padding', 'compact' );
  title( layout, 'CDAC Transient Waveforms and Switching Energy', 'FontSize', 21, 'Color', ink );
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

    energyAxis = nexttile;
    energy = energyPicojoules( iScheme, : );
    bar( trials, energy, 0.62, 'FaceColor', blue, 'EdgeColor', 'none' );
    ylim( energyLimits );
    ylabel( 'Net Energy (pJ)' );
    title( sprintf( 'Total = %.3f pJ', switchingEnergyFemtojoules( iScheme ) / 1000 ), 'FontSize', 15, 'Color', ink );
    showValue = energy >= 0.05 * peakEnergy;
    labels = compose( '%.2f', energy( showValue ) );
    text( trials( showValue ), energy( showValue ) + 0.025 * peakEnergy, labels, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 10.5, 'Color', ink );

    set( [ voltageAxis, energyAxis ], 'XTick', trials, 'XLim', [ edges( 1 ), edges( end ) ], 'TickLength', [ 0, 0 ], 'FontSize', 12, 'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.11, 'XColor', ink, 'YColor', ink, 'Box', 'off' );
  end
  xlabel( layout, 'Bit Trial', 'FontSize', 14, 'FontWeight', 'bold' );
end
