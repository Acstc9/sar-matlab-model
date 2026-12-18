function drawINLDNL( dnlLsb, inlLsb, p )
  switch p.testType
    case "ramp"
      methods = "Ramp histogram";
    case "static"
      methods = "Sine code density";
    case "transition"
      methods = "DC transition (bisection)";
    case "selective"
      methods = "Selective code measurement";
    case "compare"
      methods = [ "Ramp histogram", "Sine code density", "DC transition (bisection)", "Selective codes" ];
      methods = methods( 1 : size( inlLsb, 2 ) );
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
  title( layout, cdacLabel( p ) );
  subtitle( layout, strjoin( methods, ' / ' ) );
  xlabel( layout, 'Code' );
  legendRows = 1 + numel( methods );
  if isscalar( methods )
    topMargin = 0.33;
  elseif levelCount == 1
    topMargin = 0.12 * legendRows;
  else
    topMargin = 0.30 * legendRows;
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
  styles = [ "b-", "r--", "k:", "m-." ];
  lineWidths = p.lineWidthPoints * [ 1, 0.7, 0.5, 0.6 ];
  maxAbs = max( abs( values ) );
  hold( ax, 'on' );
  for iMethod = 1 : numel( methods )
    curve = values( :, iMethod );
    label = sprintf( '%s   %.3f', methods( iMethod ), maxAbs( iMethod ) );
    plot( ax, 1 : numel( curve ), curve, styles( iMethod ), 'LineWidth', lineWidths( iMethod ), 'DisplayName', label );
  end
  ylabel( ax, metric + " (LSB)" );
  xlim( ax, [ 0, p.codeCount - 1 ] );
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
