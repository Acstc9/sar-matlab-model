function plotDecisionTree( transitionVolts, p, iLevel )
  arguments
    transitionVolts
    p
    iLevel = numel( p.mismatchLevels )
  end

  ideal = ( 1 : p.codeCount - 1 )' * p.nominalLsbVolts - p.comparatorReferenceShiftVolts;
  measured = transitionVolts( :, iLevel );
  example = configTransient( p );
  code = sum( example.inputVolts >= ideal );
  % Each decision bisects the remaining block of output codes.
  stride = 2 .^ ( p.resolutionBits : -1 : 1 );
  path = floor( code ./ stride ) .* stride + stride / 2;

  switch p.testType
    case "transition"
      method = 'DC Bisection';
    case "ramp"
      method = 'Ramp Histogram';
    case "static"
      method = 'Sine Histogram';
    case "selective"
      method = 'Selective Codes';
  end

  width = min( 1440, max( 900, 100 * p.codeCount ) );
  figure( 'Color', 'w', 'Position', [ 40, 40, width, 850 ] );
  layout = tiledlayout( 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );
  title( layout, sprintf( '%d-bit SAR Decision Tree', p.resolutionBits ), 'FontSize', 17 );
  subtitle( layout, sprintf( '%s  |  %s', cdacLabel( p ), method ), 'FontSize', 12 );
  ylabel( layout, 'Bit Trial' );
  blue = [ 0, 0.16, 0.76 ];
  red = [ 0.83, 0.12, 0.12 ];

  upper = nexttile;
  [centers, idealLines] = drawTree( upper, ideal, p, '-' );
  xline( upper, example.inputVolts, '--', 'Color', blue );
  plot( upper, [ ideal( path ); centers( code + 1 ) ], 1 : p.resolutionBits + 1, 'o-', 'Color', red, 'LineWidth', 2, 'MarkerSize', 4 );
  title( upper, sprintf( 'Ideal  |  V_{in} = %.5g V  |  Code %s', example.inputVolts, dec2bin( code, p.resolutionBits ) ) );
  xlabel( upper, 'Input Voltage (V)' );

  lower = nexttile;
  [ ~, referenceLines ] = drawTree( lower, ideal, p, '--' );
  [centers, measuredLines, trials] = drawTree( lower, measured, p, '-' );
  [peak, index] = max( abs( measured - ideal ) );
  if peak > 0
    arrow = '>';
    if measured( index ) < ideal( index )
      arrow = '<';
    end
    plot( lower, [ ideal( index ), measured( index ) ], [ trials( index ), trials( index ) ], 'Color', blue, 'LineWidth', 1.5, 'Marker', arrow, 'MarkerIndices', 2 );
  end
  title( lower, sprintf( '%.3g%% Unit-Capacitor Mismatch SD  |  Max Shift %.3f LSB at T_{%d}', 100 * p.mismatchLevels( iLevel ), peak / p.nominalLsbVolts, index ) );
  referenceLines( 1 ).DisplayName = 'Ideal';
  measuredLines( 1 ).DisplayName = method;
  keys = [ referenceLines( 1 ), measuredLines( 1 ) ];
  collapsed = diff( [ 0; measured; p.vRef ] ) <= 0;
  if any( collapsed )
    leafRow = repmat( p.resolutionBits + 1, nnz( collapsed ), 1 );
    keys( 3 ) = plot( lower, centers( collapsed ), leafRow, 'x', 'Color', blue, 'DisplayName', 'Unresolved code' );
  end
  legend( lower, keys, 'Location', 'northeast' );
  xlabel( lower, 'Output Code' );
  linkaxes( [ upper, lower ], 'xy' );
  lower.XAxis.LimitsChangedFcn = @( ~, ~ ) updateView();
  updateView();

  function updateView()
    position = getpixelposition( lower );
    pixelsPerVolt = position( 3 ) / diff( lower.XLim );
    % Fade closely spaced branches until the view is zoomed in.
    for trial = 1 : p.resolutionBits
      spacing = pixelsPerVolt * p.vRef / 2 ^ trial;
      contrast = min( 1, spacing / 5 );
      idealLines( trial ).Color = 1 - contrast * [ 0.92, 0.90, 0.85 ];
      referenceLines( trial ).Color = 1 - contrast * [ 0.58, 0.58, 0.58 ];
      measuredLines( trial ).Color = 1 - contrast * ( 1 - red );
    end
    visible = find( ~collapsed & centers >= lower.XLim( 1 ) & centers <= lower.XLim( 2 ) );
    spacing = ( 8 * p.resolutionBits + 16 ) / pixelsPerVolt;
    [ ~, labels ] = uniquetol( centers( visible ), spacing, 'DataScale', 1 );
    indices = visible( labels );
    lower.XTick = centers( indices );
    lower.XTickLabel = dec2bin( indices - 1, p.resolutionBits );
  end
end

function [centers, branches, trials] = drawTree( ax, transitions, p, style )
  edges = [ 0; transitions; p.vRef ];
  centers = ( edges( 1 : end - 1 ) + edges( 2 : end ) ) / 2;
  branches = gobjects( p.resolutionBits, 1 );
  trials = nan( size( transitions ) );
  hold( ax, 'on' );
  for iBit = 1 : p.resolutionBits
    step = 2 ^ ( p.resolutionBits - iBit );
    nodes = transitions( step : 2 * step : end );
    trials( step : 2 * step : end ) = iBit;
    if step == 1
      children = centers;
    else
      children = transitions( step / 2 : step : end );
    end
    x = [ children( 1 : 2 : end ), nodes, children( 2 : 2 : end ), nan( size( nodes ) ) ]';
    y = repmat( iBit + [ 1; 0; 1; NaN ], numel( nodes ), 1 );
    branches( iBit ) = plot( ax, x( : ), y, style, 'LineWidth', 0.85 );
  end
  set( ax, 'YDir', 'reverse', 'YTick', 1 : p.resolutionBits, 'YGrid', 'on', 'GridAlpha', 0.1 );
  xlim( ax, [ 0, p.vRef ] );
  ylim( ax, [ 0.7, p.resolutionBits + 1.1 ] );
end
