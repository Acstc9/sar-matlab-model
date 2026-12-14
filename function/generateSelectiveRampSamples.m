function [inputVoltageSamples, stimulus] = generateSelectiveRampSamples( p )
  calibrationIntervalsLsb = p.calibrationStartLsb + ( 0 : p.calibrationWidthLsb - 1 );
  intervalStartsLsb = [ p.measurementIntervalsLsb, calibrationIntervalsLsb ];
  offsetsLsb = ( 0.5 : p.samplesPerLsb - 0.5 )' / p.samplesPerLsb;
  rampLsb = intervalStartsLsb + offsetsLsb;
  inputVoltageSamples = rampLsb( : ) * p.nominalLsbVolts;
  stimulus.stepVolts = p.nominalLsbVolts / p.samplesPerLsb;
end
