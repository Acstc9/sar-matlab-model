function [binaryCodes, switchingEnergyFemtojoules] = convertADCSamples( capacitorArray, p, inputVoltageSamples )
  binaryCodes = nan( p.sampleCount, p.resolutionBits );
  if nargout > 1
    switchingEnergyFemtojoules = nan( p.sampleCount, 1 );
    for iSample = 1 : p.sampleCount
      [binaryCodes( iSample, : ), switchingEnergyFemtojoules( iSample )] = singleEndedSarADC( capacitorArray, p, inputVoltageSamples( iSample ) );
    end
  else
    for iSample = 1 : p.sampleCount
      binaryCodes( iSample, : ) = singleEndedSarADC( capacitorArray, p, inputVoltageSamples( iSample ) );
    end
  end
end
