p = configFFT();
clear dnlLsb inlLsb switchingEnergyFemtojoules meanSwitchingEnergyFemtojoules
[inputVoltageSamples, stimulus] = generateSineSamples( p );
spectra = cell( 1, numel( p.mismatchLevels ) );
if p.measureSwitchingEnergy
  meanSwitchingEnergyFemtojoules = nan( size( p.mismatchLevels ) );
end

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  if p.measureSwitchingEnergy
    [binaryCodes, switchingEnergyFemtojoules] = convertADCSamples( capacitorArray, p, inputVoltageSamples );
    meanSwitchingEnergyFemtojoules( iLevel ) = mean( switchingEnergyFemtojoules );
  else
    binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
  end
  outputVolts = idealDAC( binaryCodes, p );
  spectrum = processAdcDataFFT( outputVolts, p );
  spectra{ iLevel } = spectrum;
  plotFrequencySpectrum( spectrum, p );
end
if numel( spectra ) > 1
  plotFrequencySpectrum( [spectra{:}], p );
end
