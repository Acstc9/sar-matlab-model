p = configSineHistogram();
clear spectrum spectra outputVolts
[inputVoltageSamples, stimulus] = generateSineSamples( p );
codeCount = 2 ^ p.resolutionBits;
dnlLsb = nan( codeCount - 2, numel( p.mismatchLevels ) );
inlLsb = nan( codeCount - 1, numel( p.mismatchLevels ) );

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
  [dnlLsb( :, iLevel ), inlLsb( :, iLevel )] = codeDensityTest( binaryCodes, p );
end
drawINLDNL( dnlLsb, inlLsb, p );
