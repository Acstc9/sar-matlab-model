p = configFFT();
inputVoltageSamples = generateSineSamples( p );
levelCount = numel( p.monteCarloMismatchLevels );

for cdacType = [ "binary", "bridge" ]
  p.cdacType = cdacType;
  enobBits = nan( p.monteCarloRuns, levelCount );

  %% Monte Carlo
  for iLevel = 1 : levelCount
    p.mismatchStd = p.monteCarloMismatchLevels( iLevel );
    parfor iRun = 1 : p.monteCarloRuns
      capacitorArray = synthesizeCDAC( p );
      binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
      outputVolts = idealDAC( binaryCodes, p );
      spectrum = processAdcDataFFT( outputVolts, p );
      enobBits( iRun, iLevel ) = spectrum.enobBits;
    end
  end
  enobDistribution.( cdacType ) = enobBits;

  %% ENOB histograms
  firstBin = floor( min( enobBits( : ) ) / p.enobBinWidth ) - 1;
  lastBin = ceil( max( enobBits( : ) ) / p.enobBinWidth ) + 1;
  binEdges = ( firstBin : lastBin ) * p.enobBinWidth;
  binCenters = binEdges( 1 : end - 1 ) + p.enobBinWidth / 2;
  figure( 'Color', 'w', 'Position', [ 100, 50, 850, 1100 ] );
  layout = tiledlayout( levelCount, 1, 'TileSpacing', 'compact' );
  title( layout, [ 'ENOB Distribution  |  ', cdacLabel( p ) ] );
  subtitle( layout, sprintf( '%d arrays per mismatch level  |  %.3g bit per bin', p.monteCarloRuns, p.enobBinWidth ) );
  xlabel( layout, 'ENOB (bits)' );
  ylabel( layout, 'Number of ADCs' );
  for iLevel = 1 : levelCount
    nexttile;
    values = enobBits( :, iLevel );
    bars = histogram( values, binEdges, 'FaceColor', 'b', 'FaceAlpha', 1, 'EdgeColor', 'w' );
    occupied = find( bars.Values > 0 );
    x = binCenters( occupied( 1 ) - 1 ) : p.enobBinWidth / 20 : binCenters( occupied( end ) + 1 );
    hold on;
    plot( x, pchip( binCenters, bars.Values, x ), 'r-', 'LineWidth', 2 );
    hold off;
    xlim( [ binEdges( 1 ), binEdges( end ) ] );
    ylim( [ 0, 1.1 * max( bars.Values ) ] );
    title( sprintf( '%.3g%% mismatch  |  Mean %.3f bits  |  SD %.3f bits', 100 * p.monteCarloMismatchLevels( iLevel ), mean( values ), std( values ) ) );
    grid on;
  end
end
