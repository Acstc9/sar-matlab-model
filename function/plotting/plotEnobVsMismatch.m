function plotEnobVsMismatch( medianEnobBits, msbHighEnobBits, p )
  figure( 'Color', 'w', 'Position', [ 100, 100, 1000, 620 ] );
  semilogx( p.mismatchStdValues, medianEnobBits, 'b-', p.worstCaseMismatchValues, msbHighEnobBits, 'k--', 'LineWidth', p.lineWidthPoints );
  title( 'ENOB vs. Unit-Capacitor Mismatch' );
  subtitle( cdacLabel( p ) );
  xlabel( 'Relative unit-capacitor mismatch' );
  ylabel( 'ENOB (bits)' );
  xlim tight;
  xtickformat( '%g' );
  set( gca, 'FontSize', 12 );
  grid on;
  legend( 'Random mismatch (median, \sigma(C)/C)', 'MSB high, others low (|\Delta C|/C)', 'Location', 'southwest' );
end
