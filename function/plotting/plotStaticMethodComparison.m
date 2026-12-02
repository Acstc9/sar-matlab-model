function [dnlLsb, inlLsb] = plotStaticMethodComparison( p, capacitorArray )
  arguments
    p = configRampHistogram()
    capacitorArray = []
  end
  if ~isempty( capacitorArray )
    p.mismatchLevels = p.mismatchStd;
  end

  rampConfig = configRampHistogram( p, p.rampStepLsb );
  sineConfig = configSineHistogram( p );
  dcConfig = configCodeTransition( p );
  rampSamples = generateRampSamples( rampConfig );
  sineSamples = generateSineSamples( sineConfig );
  codeCount = 2 ^ p.resolutionBits;
  dnlLsb = nan( codeCount - 2, 3, numel( p.mismatchLevels ) );
  inlLsb = nan( codeCount - 1, 3, numel( p.mismatchLevels ) );

  for iLevel = 1 : numel( p.mismatchLevels )
    p.mismatchStd = p.mismatchLevels( iLevel );
    if isempty( capacitorArray )
      testedArray = synthesizeCDAC( p );
    else
      testedArray = capacitorArray;
    end
    binaryCodes = convertADCSamples( testedArray, rampConfig, rampSamples );
    [dnlLsb( :, 1, iLevel ), inlLsb( :, 1, iLevel )] = codeDensityTest( binaryCodes, rampConfig );
    binaryCodes = convertADCSamples( testedArray, sineConfig, sineSamples );
    [dnlLsb( :, 2, iLevel ), inlLsb( :, 2, iLevel )] = codeDensityTest( binaryCodes, sineConfig );
    [dnlLsb( :, 3, iLevel ), inlLsb( :, 3, iLevel )] = codeTransitionTest( testedArray, dcConfig );
  end
  p.testType = "compare";
  drawINLDNL( dnlLsb, inlLsb, p );
end
