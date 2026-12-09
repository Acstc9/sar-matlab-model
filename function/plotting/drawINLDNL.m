function drawINLDNL( dnlLsb, inlLsb, p )
  switch p.testType
    case "ramp"
      methods = "Ramp histogram";
    case "static"
      methods = "Sine code density";
    case "transition"
      methods = "DC transition (bisection)";
    case "compare"
      methods = [ "Ramp histogram", "Sine code density", "DC transition (bisection)" ];
  end

  % Rows are codes, columns are methods, and pages are mismatch levels.
  inlLsb = reshape( inlLsb, size( inlLsb, 1 ), numel( methods ), [] );
  dnlLsb = reshape( dnlLsb, size( dnlLsb, 1 ), numel( methods ), [] );
  levelCount = size( inlLsb, 3 );
  if levelCount == 1
    levels = p.mismatchStd;
  else
    levels = p.mismatchLevels;
  end

  figureHeight = max( 700, 420 * levelCount );
  fig = figure( 'Color', 'w', 'Position', [40, 40, 1050, figureHeight] );
  layout = tiledlayout( fig, 2 * levelCount, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );
  title( layout, cdacLabel( p ) + "  |  " + strjoin( methods, ' / ' ) );
  xlabel( layout, 'Code' );
  topMargin = 0.33;
  if numel( methods ) > 1 && levelCount > 1
    topMargin = 1.25;
  end
  inlLimits = metricLimits( inlLsb, topMargin );
  dnlLimits = metricLimits( dnlLsb, topMargin );

  for iLevel = 1 : levelCount
    mismatchLabel = sprintf( '%.3g%% unit-capacitor mismatch SD', 100 * levels( iLevel ) );
    ax = nexttile( layout );
    drawMetric( ax, inlLsb( :, :, iLevel ), inlLimits, "INL", methods, p );
    title( ax, "Integral Nonlinearity (Endpoint Fit)  |  " + mismatchLabel );
    ax = nexttile( layout );
    drawMetric( ax, dnlLsb( :, :, iLevel ), dnlLimits, "DNL", methods, p );
    title( ax, "Differential Nonlinearity  |  " + mismatchLabel );
  end
end

function limits = metricLimits( values, topMargin )
  low = min( 0, min( values, [], 'all' ) );
  high = max( 0, max( values, [], 'all' ) );
  span = max( 0.02, high - low );
  limits = [ low - 0.08 * span, high + topMargin * span ];
end

function drawMetric( ax, values, limits, metric, methods, p )
  styles = [ "b-", "r--", "k:" ];
  lineWidths = p.lineWidthPoints * [ 1, 0.7, 0.5 ];
  maxAbs = max( abs( values ) );
  hold( ax, 'on' );
  for iMethod = 1 : numel( methods )
    curve = values( :, iMethod );
    label = sprintf( '%s   %.3f', methods( iMethod ), maxAbs( iMethod ) );
    plot( ax, 1 : numel( curve ), curve, styles( iMethod ), 'LineWidth', lineWidths( iMethod ), 'DisplayName', label );
  end
  ylabel( ax, metric + " (LSB)" );
  xlim( ax, [0, 2 ^ p.resolutionBits - 1] );
  ylim( ax, limits );
  grid( ax, 'on' );
  if isscalar( methods )
    label = sprintf( 'Max ABS(%s) = %.3f LSB', metric, maxAbs );
    text( ax, 0.985, 0.95, label, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top' );
  else
    key = legend( ax, 'Location', 'northeast', 'NumColumns', 1, 'FontSize', 9 );
    title( key, "Max ABS(" + metric + ") in LSB" );
  end
end
