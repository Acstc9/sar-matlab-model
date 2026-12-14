function p = configStaticMethodComparison( adc )
  arguments
    adc = configRampHistogram()
  end
  p = adc;
  p.testType = "compare";
  p.sine = configSineHistogram( adc );
  p.dc = configCodeTransition( adc );
  if adc.testType == "selective"
    p.ramp = configRampHistogram( adc );
    p.selective = adc;
  else
    p.ramp = configRampHistogram( adc, adc.rampStepLsb );
    if adc.cdacType == "binary"
      p.selective = configSelectiveCode( adc );
    end
  end
end
