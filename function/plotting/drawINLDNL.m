function drawINLDNL( dnlLsb, inlLsb, p )
  if p.cdacType == "bridge"
    cdacName = sprintf( 'Bridge CDAC (%d+%d)', p.msbBitCount, p.lsbBitCount );
  else
    cdacName = 'Binary-weighted CDAC';
  end
  switch p.testType
    case "ramp"
      methods = "Ramp histogram";
    case "static"
      methods = "Sine code density";
    case "transition"
      methods = "DC bisection";
    case "compare"
      methods = [ "Ramp histogram", "Sine code density", "DC bisection" ];
  end

  figure( 'Color', 'w', 'Position', [ 100, 100, 1080, 750 ] );
  subplot( 2, 1, 1 );
  drawMetric( inlLsb, "INL", methods, p );
  title( 'Integral Nonlinearity (Endpoint Fit)' );
  subtitle( sprintf( '%s  |  %.3g%% unit-capacitor mismatch SD  |  %s', cdacName, 100 * p.mismatchStd, strjoin( methods, ' / ' ) ) );
  subplot( 2, 1, 2 );
  drawMetric( dnlLsb, "DNL", methods, p );
  title( 'Differential Nonlinearity' );
  xlabel( 'Code' );
end

function drawMetric( values, metric, methods, p )
  styles = [ "b-", "r--", "k:" ];
  lineWidths = p.lineWidthPoints * [ 1, 0.7, 0.5 ];
  if isscalar( methods )
    values = values( : );
  end
  hold on;
  for iMethod = 1 : numel( methods )
    curve = values( :, iMethod );
    label = sprintf( '%s   %.3f', methods( iMethod ), max( abs( curve ) ) );
    plot( 1 : numel( curve ), curve, styles( iMethod ), 'LineWidth', lineWidths( iMethod ), 'DisplayName', label );
  end
  ylabel( metric + " (LSB)" );
  xlim( [ 0, 2 ^ p.resolutionBits - 1 ] );
  ylim padded;
  grid on;
  key = legend( 'Location', 'northeast', 'NumColumns', 1 );
  title( key, "Max ABS(" + metric + ") in LSB" );
  drawnow;

  % Raise the upper limit only when a curve would touch the legend.
  ax = gca;
  firstCode = floor( ( key.Position( 1 ) - ax.Position( 1 ) ) / ax.Position( 3 ) * ax.XLim( 2 ) );
  peakUnderLegend = max( values( max( 1, firstCode ) : end, : ), [], 'all' );
  heightBelowLegend = ( key.Position( 2 ) - ax.Position( 2 ) ) / ax.Position( 4 ) - 0.03;
  upperLimit = ax.YLim( 1 ) + ( peakUnderLegend - ax.YLim( 1 ) ) / heightBelowLegend;
  ylim( [ ax.YLim( 1 ), max( ax.YLim( 2 ), upperLimit ) ] );
end
