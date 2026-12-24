function transitionVolts = measureDCTransitions( capacitorArray, p )
  sarADC = selectSarADC( p );
  toleranceVolts = p.transitionToleranceLsb * p.nominalLsbVolts;
  transitionVolts = nan( p.codeCount - 1, 1 );

  for iCode = 1 : p.codeCount - 1
    lowVolts = 0;
    highVolts = p.vRef;
    while highVolts - lowVolts > toleranceVolts
      trialVolts = ( lowVolts + highVolts ) / 2;
      bits = sarADC( capacitorArray, p, trialVolts );
      if bi2de( bits, 'left-msb' ) >= iCode
        highVolts = trialVolts;
      else
        lowVolts = trialVolts;
      end
    end
    transitionVolts( iCode ) = ( lowVolts + highVolts ) / 2;
  end
end
