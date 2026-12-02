function plotFrequencySpectrum( spectra, p )
  frequencyKilohertz = ( 2 : p.sampleCount / 2 )' * p.sampleRateHz / p.sampleCount / 1e3;
  levelCount = numel( spectra );
  figureHeight = max( 600, 300 * levelCount );
  fig = figure( 'Color', 'w', 'Position', [100, 100, 1000, figureHeight] );
  if isscalar( spectra )
    ax = axes( fig );
    drawSpectrum( ax, frequencyKilohertz, spectra, p );
    title( ax, 'ADC Frequency Spectrum' );
    subtitle( ax, sprintf( '%s  |  %.3g%% unit-capacitor mismatch SD', cdacLabel( p ), 100 * p.mismatchStd ) );
    xlabel( ax, 'Frequency (kHz)' );
    return;
  end

  layout = tiledlayout( fig, levelCount, 1, 'TileSpacing', 'compact', 'Padding', 'compact' );
  title( layout, "ADC Frequency Spectrum  |  " + cdacLabel( p ) );
  xlabel( layout, 'Frequency (kHz)' );
  for iLevel = 1 : levelCount
    ax = nexttile( layout );
    drawSpectrum( ax, frequencyKilohertz, spectra( iLevel ), p );
    title( ax, sprintf( '%.3g%% unit-capacitor mismatch SD', 100 * p.mismatchLevels( iLevel ) ) );
  end
end

function drawSpectrum( ax, frequencyKilohertz, spectrum, p )
  plot( ax, frequencyKilohertz, spectrum.binMagnitudeDbfs, 'b-', 'LineWidth', p.lineWidthPoints );
  ylabel( ax, 'Magnitude (dBFS)' );
  xlim( ax, [0, p.sampleRateHz / 2] / 1e3 );
  ylim( ax, p.spectrumMagnitudeLimitsDbfs );
  grid( ax, 'on' );
  performance = { sprintf( 'SNDR: %.2f dB', spectrum.sndrDb ), sprintf( 'ENOB: %.3f bits', spectrum.enobBits ) };
  text( ax, 0.97, 0.93, performance, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top' );
end
