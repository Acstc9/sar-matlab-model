function plotStaticMonteCarlo( inl, dnl, p )
  figure( 'Color', 'w', 'Position', [ 80, 50, 1100, 960 ] );
  tiledlayout( 2, 1, 'TileSpacing', 'compact' );
  drawDeviation( inl, 'INL', p );
  drawDeviation( dnl, 'DNL', p );
end

function drawDeviation( deviation, metric, p )
  nexttile;
  hold on;
  cbw = plot( deviation.binarySd, 'b-', 'LineWidth', p.lineWidthPoints );
  bridgeLine = plot( deviation.bridgeSd, 'r--', 'LineWidth', p.lineWidthPoints );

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
  title( [ 'Standard Deviation of ', metric, ' Comparison' ] );
  xlabel( 'Code' );
  ylabel( [ '\sigma_{', metric, '} (LSB)' ] );
  xlim( [ 0, p.codeCount - 1 ] );
  peak = max( [ deviation.binarySd; deviation.bridgeSd; limits( 4, : ).'; 0.01 ] );
  ylim( [ 0, 1.4 * peak ] );
  legend( [ cbw, bridgeLine ], { 'CBW', 'Bridge' }, 'Location', 'northeast', 'FontWeight', 'bold' );
  info = {
    sprintf( 'N = %d  |  Sine code density', p.staticMonteCarloRuns )
    sprintf( 'mismatch = %.2f %%', 100 * p.mismatchStd )
    'comparator input referred noise = 0 uV'
    sprintf( 'CBW \\sigma_{%s} max = %.2f LSB', metric, max( deviation.binarySd ) )
    sprintf( 'Bridge \\sigma_{%s} max = %.2f LSB', metric, max( deviation.bridgeSd ) )
  };
  text( 0.01, 0.98, info, 'Units', 'normalized', 'VerticalAlignment', 'top', 'FontWeight', 'bold' );
  box on;
  grid on;
end
