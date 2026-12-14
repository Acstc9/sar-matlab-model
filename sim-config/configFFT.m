function p = configFFT( p )
  arguments
    p = createADCParameters()
  end
  p.testType = "fft";
  p.sampleCount = 2 ^ 10;
  p.inputCycleCount = 61;
  p.spectrumMagnitudeLimitsDbfs = [ -120, 5 ];
end
