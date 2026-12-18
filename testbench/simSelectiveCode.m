p = configSelectiveCode();
clear spectrum spectra outputVolts
[inputVoltageSamples, stimulus] = generateSelectiveRampSamples( p );
dnlLsb = nan( p.codeCount - 2, numel( p.mismatchLevels ) );
inlLsb = nan( p.codeCount - 1, numel( p.mismatchLevels ) );

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
  transitionVolts = transitionsFromSelectiveCodes( binaryCodes, p );
  [dnlLsb( :, iLevel ), inlLsb( :, iLevel )] = linearityFromTransitions( transitionVolts, p );
end
drawINLDNL( dnlLsb, inlLsb, p );
