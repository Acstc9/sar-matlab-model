function p = configSelectiveCode( p )
  arguments
    p = createADCParameters()
  end
  p.cdacType = "binary";
  p.testType = "selective";
  p.samplesPerLsb = 256;
  p.marginLsb = 3;
  p.calibrationWidthLsb = 2;

  startLsb = round( p.codeCount * 4050 / 4096 );
  p.calibrationStartLsb = min( startLsb, p.codeCount - p.calibrationWidthLsb );

  % Code 2 represents even codes because the first code is truncated at ground.
  p.representativeCodes = [ 2, 2 .^ ( 1 : p.resolutionBits - 1 ) - 1 ];

  intervalsLsb = p.representativeCodes + ( -p.marginLsb : p.marginLsb )';
  intervalsLsb = unique( intervalsLsb( : )' );
  p.measurementIntervalsLsb = intervalsLsb( intervalsLsb >= 0 & intervalsLsb < p.codeCount );
  p.measurementSampleCount = numel( p.measurementIntervalsLsb ) * p.samplesPerLsb;
  p.sampleCount = p.measurementSampleCount + p.calibrationWidthLsb * p.samplesPerLsb;
end
