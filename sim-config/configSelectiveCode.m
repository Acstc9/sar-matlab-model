function p = configSelectiveCode( p )
  arguments
    p = createADCParameters()
  end
  p.cdacType = "binary";
  p.testType = "selective";

  %% User settings
  p.samplesPerLsb = 256;
  p.marginLsb = 10;
  p.calibrationWidthLsb = 2;

  %% Derived parameters
  p.calibrationStartLsb = p.codeCount - 2;

  % Group by trailing ones. Split switching also groups even codes by trailing zeros.
  powersOfTwo = 2 .^ ( 1 : p.resolutionBits - 1 );
  if p.switchingScheme == "split"
    p.representativeCodes = [ powersOfTwo - 1, powersOfTwo ];
    p.codeStrides = 2 * [ powersOfTwo, powersOfTwo ];
  else
    p.representativeCodes = [ 2, powersOfTwo - 1 ];
    p.codeStrides = 2 .^ ( 1 : p.resolutionBits );
  end

  intervalsLsb = p.representativeCodes + ( -p.marginLsb : p.marginLsb )';
  intervalsLsb = unique( intervalsLsb( : )' );
  p.measurementIntervalsLsb = intervalsLsb( intervalsLsb >= 0 & intervalsLsb < p.codeCount );
  p.measurementSampleCount = numel( p.measurementIntervalsLsb ) * p.samplesPerLsb;
  p.sampleCount = p.measurementSampleCount + p.calibrationWidthLsb * p.samplesPerLsb;
end
