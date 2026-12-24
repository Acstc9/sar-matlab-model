function plotTransient( transient, switchingEnergyFemtojoules, p )
  trials = 1 : p.resolutionBits;
  edges = 0.5 : p.resolutionBits + 0.5;
  figure( 'Color', 'w', 'Position', [ 100, 100, 1000, 700 ] );
  layout = tiledlayout( 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );

  voltageAxis = nexttile;
  stairs( edges, [ transient.cdacOutputVolts, transient.cdacOutputVolts( end ) ], 'b-', 'LineWidth', p.lineWidthPoints );
  hold on;
  plot( trials, transient.cdacOutputVolts, 'bo', 'MarkerFaceColor', 'b' );
  title( 'CDAC Transient Waveform' );
  subtitle( sprintf( '%s  |  V_{in} = %.4g V  |  %.3g%% unit-capacitor mismatch SD', cdacLabel( p ), p.inputVolts, 100 * p.mismatchStd ), 'FontSize', 11 );
  ylabel( 'Top-Plate Voltage (V)' );
  ylim padded;
  grid on;

  energyAxis = nexttile;
  bar( trials, transient.stepEnergyFemtojoules, 0.65, 'FaceColor', 'b', 'EdgeColor', 'none' );
  limits = ylim;
  ylim( [ limits( 1 ), 1.15 * limits( 2 ) ] );
  labels = compose( '%.2f', transient.stepEnergyFemtojoules );
  text( trials, transient.stepEnergyFemtojoules + 0.01 * diff( limits ), labels, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom' );
  title( 'CDAC Switching Energy' );
  text( 0.98, 0.93, sprintf( 'Total = %.2f fJ', switchingEnergyFemtojoules ), 'Units', 'normalized', 'HorizontalAlignment', 'right', 'FontWeight', 'bold' );
  ylabel( 'Energy (fJ)' );
  grid on;

  linkaxes( [ voltageAxis, energyAxis ], 'x' );
  set( [ voltageAxis, energyAxis ], 'XTick', trials, 'XLim', [ edges( 1 ), edges( end ) ], 'TickLength', [ 0, 0 ], 'FontSize', 12 );
  xlabel( layout, 'Bit Trial' );
end
