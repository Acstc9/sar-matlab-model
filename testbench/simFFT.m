p = configFFT();
clear dnlLsb inlLsb
[inputVoltageSamples, stimulus] = generateSineSamples( p );
spectra = cell( 1, numel( p.mismatchLevels ) );

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
  outputVolts = idealDAC( binaryCodes, p );
  spectrum = processAdcDataFFT( outputVolts, p );
  spectra{ iLevel } = spectrum;
  plotFrequencySpectrum( spectrum, p );
end
if numel( spectra ) > 1
  plotFrequencySpectrum( [spectra{:}], p );
end
