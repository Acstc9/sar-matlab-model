function p = createADCParameters( cdacType )
  %% User settings
  arguments
    cdacType = "bridge"
  end
  p.cdacType = string( cdacType );
  p.switchingScheme = "conventional"; % "conventional", "mcs", "imcs" or "split" (binary only)
  p.msbBitCount = 6;
  p.lsbBitCount = 6;
  p.vRef = 1;
  p.unitCapacitanceFemtofarads = 10;
  p.sampleRateHz = 1e6;
  p.mismatchLevels = linspace( 0, 0.01, 5 );
  p.mismatchStd = 0.01; % A single CDAC draw
  p.comparatorNoiseStdVolts = 0;
  p.lineWidthPoints = 2.5;

  %% Derived parameters
  p.resolutionBits = p.msbBitCount + p.lsbBitCount;
  p.codeCount = 2 ^ p.resolutionBits;
  p.vCM = p.vRef / 2;
  p.nominalLsbVolts = p.vRef / p.codeCount;
  p.comparatorReferenceShiftVolts = p.nominalLsbVolts / 2;
end
