p = configCodeTransition();
clear spectrum spectra outputVolts inputVoltageSamples stimulus binaryCodes
transitionVolts = nan( p.codeCount - 1, numel( p.mismatchLevels ) );
dnlLsb = nan( p.codeCount - 2, numel( p.mismatchLevels ) );
inlLsb = nan( p.codeCount - 1, numel( p.mismatchLevels ) );

for iLevel = 1 : numel( p.mismatchLevels )
  p.mismatchStd = p.mismatchLevels( iLevel );
  capacitorArray = synthesizeCDAC( p );
  transitionVolts( :, iLevel ) = measureDCTransitions( capacitorArray, p );
  [dnlLsb( :, iLevel ), inlLsb( :, iLevel )] = linearityFromTransitions( transitionVolts( :, iLevel ), p );
end
drawINLDNL( dnlLsb, inlLsb, p );
plotDecisionTree( transitionVolts, p );
