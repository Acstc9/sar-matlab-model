function p = configEnobVsMismatch( cdacType )
  arguments
    cdacType = "binary"
  end
  p = configFFT( createADCParameters( cdacType ) );
  p.mismatchStdValues = [ 0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1 ];
  p.arraysPerMismatchLevel = 100;
  p.worstCaseMismatchValues = 0.0001 : 0.0001 : 0.1;
end
