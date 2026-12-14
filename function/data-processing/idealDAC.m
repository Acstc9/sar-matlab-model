function outputVolts = idealDAC( binaryCodes, p )
  decimalCodes = bi2de( binaryCodes, 'left-msb' );
  outputVolts = decimalCodes * p.nominalLsbVolts;
end
