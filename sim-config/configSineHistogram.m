function p = configSineHistogram( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "static";
  p.dnlToleranceLsb = 0.1;
  p.dnlConfidenceLevel = 0.99;
  p.staticToneFractionOfNyquist = 0.5;

  % Static Monte Carlo
  p.staticMonteCarloRuns = 1000;
  p.arraysPerGroup = 50;

  % Set the record length and select a coprime cycle count.
  normalCutoff = norminv( ( 1 + p.dnlConfidenceLevel ) / 2 );
  minimumSampleCount = pi * 2 ^ ( p.resolutionBits - 1 ) * ( normalCutoff / p.dnlToleranceLsb ) ^ 2;
  p.sampleCount = ceil( minimumSampleCount );
  targetCycles = p.sampleCount * p.staticToneFractionOfNyquist / 2;
  candidateCycles = 1 : ceil( p.sampleCount / 2 ) - 1;
  coprimeCycles = candidateCycles( gcd( candidateCycles, p.sampleCount ) == 1 );
  [ ~, iClosest ] = min( abs( coprimeCycles - targetCycles ) );
  p.inputCycleCount = coprimeCycles( iClosest );
end
