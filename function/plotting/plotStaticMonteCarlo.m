function plotStaticMonteCarlo( inl, dnl, p )
  columns = numel( p.switchingScheme );
  figure( 'Color', 'w', 'Position', [ 80, 50, 1100 + 500 * ( columns - 1 ), 960 ] );
  layout = tiledlayout( 2, columns, 'TileSpacing', 'compact' );
  title( layout, 'Single-Ended SAR ADC  |  Static Monte Carlo' );
  subtitle( layout, sprintf( '%d arrays per CDAC  |  %.3g%% unit-capacitor mismatch SD  |  Sine code density  |  0 uV comparator noise', p.staticMonteCarloRuns, 100 * p.mismatchStd ) );
  drawRow( inl, 'INL', p );
  drawRow( dnl, 'DNL', p );
end

function drawRow( deviations, metric, p )
  peak = 0.01;
  for data = deviations
    peak = max( [ peak; data.binarySd; data.bridgeSd; data.limits( 4, : ).' ] );
  end
  schemes = p.switchingScheme;
  for iScheme = 1 : numel( schemes )
    p.switchingScheme = schemes( iScheme );
    drawDeviation( deviations( iScheme ), metric, peak, p );
  end
end

function drawDeviation( deviation, metric, peak, p )
  nexttile;
  hold on;
  [ ~, scheme, bridge ] = cdacLabel( p );
  curves = plot( deviation.binarySd, 'b-', 'LineWidth', p.lineWidthPoints, 'DisplayName', 'CBW' );
  info = { sprintf( 'CBW \\sigma_{%s} max = %.2f LSB', metric, max( deviation.binarySd ) ) };
  if ~isempty( deviation.bridgeSd )
    curves( 2 ) = plot( deviation.bridgeSd, 'r--', 'LineWidth', p.lineWidthPoints, 'DisplayName', bridge );
    info{ 2 } = sprintf( 'Bridge \\sigma_{%s} max = %.2f LSB', metric, max( deviation.bridgeSd ) );
  end

  % Follow the highest binary peaks seen from either end of the code range.
  leftPeaks = deviation.binarySd == cummax( deviation.binarySd );
  rightPeaks = deviation.binarySd == cummax( deviation.binarySd, 1, 'reverse' );
  peaks = find( leftPeaks | rightPeaks );
  codes = 1 : numel( deviation.binarySd );
  envelope = pchip( peaks, deviation.binarySd( peaks ), codes );
  plot( codes, max( envelope, deviation.binarySd.' ), 'Color', [ 0.55, 0.15, 0.12 ], 'LineWidth', 1.2 );

  limits = deviation.limits;
  selectedCodes = deviation.selectedCodes;
  orange = [ 0.95, 0.49, 0.08 ];
  halfWidth = p.codeCount / 128;
  lowerWhisker = limits( 2, : ) - limits( 1, : );
  upperWhisker = limits( 4, : ) - limits( 2, : );
  errorbar( selectedCodes, limits( 2, : ), lowerWhisker, upperWhisker, 'LineStyle', 'none', 'Color', orange, 'LineWidth', 1.4 );
  boxCodes = selectedCodes + halfWidth * [ -1; 1; 1; -1 ];
  patch( boxCodes, limits( [ 2, 2, 3, 3 ], : ), orange, 'EdgeColor', 'none' );
  hold off;
  title( [ scheme, '  |  Standard Deviation of ', metric ] );
  xlabel( 'Code' );
  ylabel( [ '\sigma_{', metric, '} (LSB)' ] );
  xlim( [ 0, p.codeCount - 1 ] );
  ylim( [ 0, 1.25 * peak ] );
  legend( curves, 'Location', 'northeast', 'FontWeight', 'bold' );
  text( 0.01, 0.98, info, 'Units', 'normalized', 'VerticalAlignment', 'top', 'FontWeight', 'bold' );
  box on;
  grid on;
end
