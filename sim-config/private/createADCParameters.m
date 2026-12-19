function p = createADCParameters( cdacType )
  arguments
    cdacType = "bridge"
  end
  %% Shared ADC and mismatch settings
  p.cdacType = string( cdacType );
  p.switchingScheme = "conventional"; % "conventional", "mcs", "imcs" or "split" (binary only)
  p.msbBitCount = 6;
  p.lsbBitCount = 6;
  p.resolutionBits = p.msbBitCount + p.lsbBitCount;
  p.codeCount = 2 ^ p.resolutionBits;
  p.vRef = 1;
  p.vCM = p.vRef / 2;
  p.nominalLsbVolts = p.vRef / p.codeCount;
  p.comparatorReferenceShiftVolts = p.nominalLsbVolts / 2;
  p.unitCapacitanceFemtofarads = 10;
  p.sampleRateHz = 1e6;
  p.mismatchLevels = linspace( 0, 0.01, 5 );
  p.mismatchStd = 0.01; % A single CDAC draw
  p.lineWidthPoints = 2.5;
end
