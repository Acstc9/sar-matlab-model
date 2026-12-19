p = configEnobMonteCarlo();
inputVoltageSamples = generateSineSamples( p );
levelCount = numel( p.monteCarloMismatchLevels );
enobDistribution = struct();

for cdacType = [ "binary", "bridge" ]
  if cdacType == "bridge" && p.switchingScheme == "split"
    continue
  end
  p.cdacType = cdacType;
  enobBits = nan( p.monteCarloRuns, levelCount );

  %% Monte Carlo
  for iLevel = 1 : levelCount
    p.mismatchStd = p.monteCarloMismatchLevels( iLevel );
    parfor iRun = 1 : p.monteCarloRuns
      capacitorArray = synthesizeCDAC( p );
      binaryCodes = convertADCSamples( capacitorArray, p, inputVoltageSamples );
      outputVolts = idealDAC( binaryCodes, p );
      spectrum = processAdcDataFFT( outputVolts, p );
      enobBits( iRun, iLevel ) = spectrum.enobBits;
    end
  end
  enobDistribution.( cdacType ) = enobBits;

  meanEnobBits = mean( enobBits, 1 );
  sdEnobBits = std( enobBits, 0, 1 );
  plotEnobDistribution( enobBits, meanEnobBits, sdEnobBits, p );
end
