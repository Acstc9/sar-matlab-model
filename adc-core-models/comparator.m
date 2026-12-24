function decision = comparator( positiveInputVolts, negativeInputVolts, p )
  noiseVolts = 0;
  if p.comparatorNoiseStdVolts ~= 0
    noiseVolts = normrnd( 0, p.comparatorNoiseStdVolts );
  end
  decision = positiveInputVolts - negativeInputVolts >= noiseVolts;
end
