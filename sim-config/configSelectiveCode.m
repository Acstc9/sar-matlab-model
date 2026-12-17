function p = configSelectiveCode( p )
  arguments
    p = createADCParameters()
  end
  p.cdacType = "binary";
  p.testType = "selective";
  p.samplesPerLsb = 256;
  p.marginLsb = 10;
  p.calibrationWidthLsb = 2;

  p.calibrationStartLsb = p.codeCount - 2;

  % Group codes by the number of trailing ones in their binary representation.
  p.representativeCodes = [ 2, 2 .^ ( 1 : p.resolutionBits - 1 ) - 1 ];

  intervalsLsb = p.representativeCodes + ( -p.marginLsb : p.marginLsb )';
  intervalsLsb = unique( intervalsLsb( : )' );
  p.measurementIntervalsLsb = intervalsLsb( intervalsLsb >= 0 & intervalsLsb < p.codeCount );
  p.measurementSampleCount = numel( p.measurementIntervalsLsb ) * p.samplesPerLsb;
  p.sampleCount = p.measurementSampleCount + p.calibrationWidthLsb * p.samplesPerLsb;
end
