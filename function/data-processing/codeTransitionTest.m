function [dnlLsb, inlLsb] = codeTransitionTest( capacitorArray, p )
  codeCount = 2 ^ p.resolutionBits;
  nominalLsbVolts = p.vRef / codeCount;
  toleranceVolts = p.transitionToleranceLsb * nominalLsbVolts;
  transitionVolts = nan( codeCount - 1, 1 );

  for iCode = 1 : codeCount - 1
    lowVolts = 0;
    highVolts = p.vRef;
    while highVolts - lowVolts > toleranceVolts
      trialVolts = ( lowVolts + highVolts ) / 2;
      bits = cbwSarADC( capacitorArray, p, trialVolts );
      if bi2de( bits, 'left-msb' ) >= iCode
        highVolts = trialVolts;
      else
        lowVolts = trialVolts;
      end
    end
    transitionVolts( iCode ) = ( lowVolts + highVolts ) / 2;
  end

  [dnlLsb, inlLsb] = linearityFromTransitions( transitionVolts, p );
end
