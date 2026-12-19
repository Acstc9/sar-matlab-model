function results = simStaticMonteCarlo( p )
  arguments
    p = configStaticMonteCarlo()
  end
  inputVoltageSamples = generateSineSamples( p );
  runScheme = @( scheme ) simulateScheme( scheme, p, inputVoltageSamples );
  [results, inl, dnl] = arrayfun( runScheme, p.switchingScheme );
  plotStaticMonteCarlo( inl, dnl, p );
end

function [results, inl, dnl] = simulateScheme( scheme, p, inputVoltageSamples )
  p.switchingScheme = scheme;
  for cdacType = [ "binary", "bridge" ]
    if cdacType == "bridge" && scheme == "split"
      results.bridge.dnlLsb = [];
      results.bridge.inlLsb = [];
      continue
    end
    p.cdacType = cdacType;
    dnlLsb = nan( p.codeCount - 2, p.staticMonteCarloRuns );
    inlLsb = nan( p.codeCount - 1, p.staticMonteCarloRuns );
    parfor iRun = 1 : p.staticMonteCarloRuns
      capacitorArray = synthesizeCDAC( p );
      binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
      transitionVolts = transitionsFromHistogram( binaryCodes, p );
      [dnlLsb( :, iRun ), inlLsb( :, iRun )] = linearityFromTransitions( transitionVolts, p );
    end
    results.( cdacType ).dnlLsb = dnlLsb;
    results.( cdacType ).inlLsb = inlLsb;
  end

  stride = max( 2, p.codeCount / 16 );
  selectedCodes = stride : stride : p.codeCount - stride;
  group = ceil( ( 1 : p.staticMonteCarloRuns )' / p.arraysPerGroup );
  inl = measureDeviation( results.binary.inlLsb, results.bridge.inlLsb, selectedCodes, group );
  dnl = measureDeviation( results.binary.dnlLsb, results.bridge.dnlLsb, selectedCodes - 1, group );
end

function deviation = measureDeviation( binary, bridge, selectedCodes, group )
  deviation.binarySd = std( binary, 0, 2 );
  deviation.bridgeSd = std( bridge, 0, 2 );
  deviation.selectedCodes = selectedCodes;
  groupSd = splitapply( @( x ) std( x, 0, 1 ), binary( selectedCodes, : ).', group );
  deviation.limits = prctile( groupSd, [ 5, 25, 75, 95 ], 1 );
end
