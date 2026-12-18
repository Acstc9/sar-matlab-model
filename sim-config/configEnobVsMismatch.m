function p = configEnobVsMismatch( cdacType )
  arguments
    cdacType = "binary"
  end
  p = configFFT( createADCParameters( cdacType ) );
  p.mismatchStdValues = logspace( -4, -2, 10 );
  p.arraysPerMismatchLevel = 100;
  p.worstCaseMismatchValues = 0.0001 : 0.0001 : p.mismatchStdValues( end );
end
