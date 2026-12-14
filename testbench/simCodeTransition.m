p = configCodeTransition();
clear spectrum spectra outputVolts inputVoltageSamples stimulus binaryCodes
dnlLsb = nan( p.codeCount - 2, numel( p.mismatchLevels ) );
inlLsb = nan( p.codeCount - 1, numel( p.mismatchLevels ) );

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  [dnlLsb( :, iLevel ), inlLsb( :, iLevel )] = codeTransitionTest( capacitorArray, p );
end
drawINLDNL( dnlLsb, inlLsb, p );
