function [dnlLsb, inlLsb, maxDnlDeviationLsb, maxInlDeviationLsb] = simStaticMethodComparison( p, capacitorArray )
  arguments
    p = configStaticMethodComparison()
    capacitorArray = []
  end
  if p.testType ~= "compare"
    p = configStaticMethodComparison( p );
  end
  if ~isempty( capacitorArray )
    p.mismatchLevels = p.mismatchStd;
  end

  rampSamples = generateRampSamples( p.ramp );
  sineSamples = generateSineSamples( p.sine );
  methodCount = 3;
  if p.cdacType == "binary"
    selectiveSamples = generateSelectiveRampSamples( p.selective );
    methodCount = 4;
  end
  dnlLsb = nan( p.codeCount - 2, methodCount, numel( p.mismatchLevels ) );
  inlLsb = nan( p.codeCount - 1, methodCount, numel( p.mismatchLevels ) );

  for iLevel = 1 : numel( p.mismatchLevels )
    p.mismatchStd = p.mismatchLevels( iLevel );
    if isempty( capacitorArray )
      testedArray = synthesizeCDAC( p );
    else
      testedArray = capacitorArray;
    end
    binaryCodes = convertADCSamples( testedArray, p.ramp, rampSamples );
    transitionVolts = transitionsFromHistogram( binaryCodes, p.ramp );
    [dnlLsb( :, 1, iLevel ), inlLsb( :, 1, iLevel )] = linearityFromTransitions( transitionVolts, p.ramp );

    binaryCodes = convertADCSamples( testedArray, p.sine, sineSamples );
    transitionVolts = transitionsFromHistogram( binaryCodes, p.sine );
    [dnlLsb( :, 2, iLevel ), inlLsb( :, 2, iLevel )] = linearityFromTransitions( transitionVolts, p.sine );

    transitionVolts = measureDCTransitions( testedArray, p.dc );
    [dnlLsb( :, 3, iLevel ), inlLsb( :, 3, iLevel )] = linearityFromTransitions( transitionVolts, p.dc );

    if p.cdacType == "binary"
      binaryCodes = convertADCSamples( testedArray, p.selective, selectiveSamples );
      transitionVolts = transitionsFromSelectiveCodes( binaryCodes, p.selective );
      [dnlLsb( :, 4, iLevel ), inlLsb( :, 4, iLevel )] = linearityFromTransitions( transitionVolts, p.selective );
    end
  end
  maxDnlDeviationLsb = max( abs( dnlLsb - dnlLsb( :, 1, : ) ), [], 1 );
  maxInlDeviationLsb = max( abs( inlLsb - inlLsb( :, 1, : ) ), [], 1 );
  drawINLDNL( dnlLsb, inlLsb, p );
end
