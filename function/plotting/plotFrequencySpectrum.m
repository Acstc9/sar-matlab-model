function plotFrequencySpectrum( spectra, p )
  frequencyKilohertz = ( 2 : p.sampleCount / 2 )' * p.sampleRateHz / p.sampleCount / 1e3;
  figure( 'Color', 'w', 'Position', [100, 100, 1000, 600] );
  if isscalar( spectra )
    plot( frequencyKilohertz, spectra.binMagnitudeDbfs, 'b-', 'LineWidth', p.lineWidthPoints );
    subtitleText = sprintf( '%s  |  %.3g%% unit-capacitor mismatch SD', cdacLabel( p ), 100 * p.mismatchStd );
    performance = { sprintf( 'SNDR: %.2f dB', spectra.sndrDb ), sprintf( 'ENOB: %.3f bits', spectra.enobBits ) };
    text( 0.97, 0.93, performance, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top' );
  else
    hold on;
    for iLevel = 1 : numel( spectra )
      spectrum = spectra( iLevel );
      label = sprintf( '%.3g%%    SNDR %.2f dB    ENOB %.3f bits', 100 * p.mismatchLevels( iLevel ), spectrum.sndrDb, spectrum.enobBits );
      plot( frequencyKilohertz, spectrum.binMagnitudeDbfs, 'LineWidth', 1, 'DisplayName', label );
    end
    hold off;
    % Keep the smaller mismatch traces visible in front of taller harmonics.
    ax = gca;
    ax.Children = flipud( ax.Children );
    legend( ax.Children, 'Location', 'northeast' );
    subtitleText = sprintf( '%s  |  Unit-capacitor mismatch SD', cdacLabel( p ) );
  end
  title( 'ADC Frequency Spectrum' );
  subtitle( subtitleText );
  xlabel( 'Frequency (kHz)' );
  ylabel( 'Magnitude (dBFS)' );
  xlim( [0, p.sampleRateHz / 2] / 1e3 );
  ylim( p.spectrumMagnitudeLimitsDbfs );
  grid on;
end
