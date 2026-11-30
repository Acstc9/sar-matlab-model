function drawINLDNL( dnlLsb, inlLsb, p )
  outputCodes = 1 : numel( dnlLsb );
  figure( 'Color', 'w' );
  plot( outputCodes, dnlLsb, 'b-', 'LineWidth', p.lineWidthPoints );
  xlabel( 'Code' );
  ylabel( 'DNL (LSB)' );
  title( 'Differential Nonlinearity' );
  maxAbsDnlLsb = max( abs( dnlLsb ) );
  legend( sprintf( 'Max ABS(DNL) = %.2f LSB', maxAbsDnlLsb ), 'Location', 'northeast' );
  xlim tight;
  ylim padded;
  grid on;

  transitionCodes = 1 : numel( inlLsb );
  figure( 'Color', 'w' );
  plot( transitionCodes, inlLsb, 'b-', 'LineWidth', p.lineWidthPoints );
  xlabel( 'Code' );
  ylabel( 'INL (LSB)' );
  title( 'Integral Nonlinearity (Endpoint Fit)' );
  maxAbsInlLsb = max( abs( inlLsb ) );
  legend( sprintf( 'Max ABS(INL) = %.2f LSB', maxAbsInlLsb ), 'Location', 'northeast' );
  xlim tight;
  ylim padded;
  grid on;
end
