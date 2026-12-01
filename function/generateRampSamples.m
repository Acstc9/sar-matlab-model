function [inputVoltageSamples, stimulus] = generateRampSamples( p )
  stimulus.stepVolts = p.vRef / p.sampleCount;
  inputVoltageSamples = ( 0.5 : p.sampleCount - 0.5 )' * stimulus.stepVolts;
end
