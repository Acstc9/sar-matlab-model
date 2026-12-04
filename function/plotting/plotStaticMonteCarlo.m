function results = plotStaticMonteCarlo( p )
  arguments
    p = configCodeTransition()
  end
  codeCount = 2 ^ p.resolutionBits;
  codeBits = de2bi( 1 : codeCount - 1, p.resolutionBits, 'left-msb' );
  for cdacType = [ "binary", "bridge" ]
    p.cdacType = cdacType;
    dnlLsb = nan( codeCount - 2, p.staticMonteCarloRuns );
    inlLsb = nan( codeCount - 1, p.staticMonteCarloRuns );
    for iRun = 1 : p.staticMonteCarloRuns
      capacitorArray = synthesizeCDAC( p );
      transitionVolts = cdacTransitions( capacitorArray, p, codeBits );
      [dnlLsb( :, iRun ), inlLsb( :, iRun )] = linearityFromTransitions( transitionVolts, p );
    end
    results.( cdacType ).dnlLsb = dnlLsb;
    results.( cdacType ).inlLsb = inlLsb;
  end

  figure( 'Color', 'w', 'Position', [ 80, 50, 1100, 960 ] );
  tiledlayout( 2, 1, 'TileSpacing', 'compact' );
  stride = max( 2, codeCount / 16 );
  selectedCodes = stride : stride : codeCount - stride;
  drawDeviation( results.binary.inlLsb, results.bridge.inlLsb, selectedCodes, 'INL', p );
  drawDeviation( results.binary.dnlLsb, results.bridge.dnlLsb, selectedCodes - 1, 'DNL', p );
end

function drawDeviation( binary, bridge, selectedCodes, metric, p )
  binarySd = std( binary, 0, 2 );
  bridgeSd = std( bridge, 0, 2 );
  nexttile;
  hold on;
  cbw = plot( binarySd, 'b-', 'LineWidth', p.lineWidthPoints );
  bridgeLine = plot( bridgeSd, 'r--', 'LineWidth', p.lineWidthPoints );

  % Follow the highest binary peaks seen from either end of the code range.
  leftPeaks = binarySd == cummax( binarySd );
  rightPeaks = binarySd == cummax( binarySd, 1, 'reverse' );
  peaks = find( leftPeaks | rightPeaks );
  codes = 1 : numel( binarySd );
  envelope = pchip( peaks, binarySd( peaks ), codes );
  plot( codes, max( envelope, binarySd.' ), 'Color', [ 0.55, 0.15, 0.12 ], 'LineWidth', 1.2 );

  % Each group gives a separate estimate of the binary SD at each selected code.
  group = ceil( ( 1 : p.staticMonteCarloRuns )' / p.arraysPerGroup );
  groupSd = splitapply( @( x ) std( x, 0, 1 ), binary( selectedCodes, : ).', group );
  limits = prctile( groupSd, [ 5, 25, 75, 95 ], 1 );
  orange = [ 0.95, 0.49, 0.08 ];
  halfWidth = 2 ^ p.resolutionBits / 128;
  lowerWhisker = limits( 2, : ) - limits( 1, : );
  upperWhisker = limits( 4, : ) - limits( 2, : );
  errorbar( selectedCodes, limits( 2, : ), lowerWhisker, upperWhisker, 'LineStyle', 'none', 'Color', orange, 'LineWidth', 1.4 );
  boxCodes = selectedCodes + halfWidth * [ -1; 1; 1; -1 ];
  patch( boxCodes, limits( [ 2, 2, 3, 3 ], : ), orange, 'EdgeColor', 'none' );
  hold off;
  title( [ 'Standard Deviation of ', metric, ' Comparison' ] );
  xlabel( 'Code' );
  ylabel( [ '\sigma_{', metric, '} (LSB)' ] );
  xlim( [ 0, 2 ^ p.resolutionBits - 1 ] );
  peak = max( [ binarySd; bridgeSd; limits( 4, : ).'; 0.01 ] );
  ylim( [ 0, 1.4 * peak ] );
  legend( [ cbw, bridgeLine ], { 'CBW', 'Bridge' }, 'Location', 'northeast', 'FontWeight', 'bold' );
  info = {
    sprintf( 'N = %d', p.staticMonteCarloRuns )
    sprintf( 'mismatch = %.2f %%', 100 * p.mismatchStd )
    'comparator input referred noise = 0 uV'
    sprintf( 'CBW \\sigma_{%s} max = %.2f LSB', metric, max( binarySd ) )
    sprintf( 'Bridge \\sigma_{%s} max = %.2f LSB', metric, max( bridgeSd ) )
  };
  text( 0.01, 0.98, info, 'Units', 'normalized', 'VerticalAlignment', 'top', 'FontWeight', 'bold' );
  box on;
  grid on;
end
