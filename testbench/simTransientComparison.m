p = configTransientComparison();
schemeCount = numel( p.switchingScheme );
binaryCodes = nan( schemeCount, p.resolutionBits );
switchingEnergyFemtojoules = nan( schemeCount, 1 );
transients = cell( 1, schemeCount );

inputVoltageSamples = ( 0 : p.codeCount - 1 )' * p.nominalLsbVolts;
outputCodes = nan( p.sampleCount, schemeCount );
energyByCodeFemtojoules = nan( p.sampleCount, schemeCount );

schemeParameters = p;
for iScheme = 1 : schemeCount
  schemeParameters.switchingScheme = p.switchingScheme( iScheme );
  capacitorArray = synthesizeCDAC( schemeParameters );
  sarADC = selectSarADC( schemeParameters );
  [binaryCodes( iScheme, : ), switchingEnergyFemtojoules( iScheme ), transients{ iScheme }] = sarADC( capacitorArray, schemeParameters, p.inputVolts );

  [sweepBits, energyByCodeFemtojoules( :, iScheme )] = convertADCSamples( capacitorArray, schemeParameters, inputVoltageSamples );
  outputCodes( :, iScheme ) = bi2de( sweepBits, 'left-msb' );
end

plotTransientComparison( [transients{:}], p );
plotSwitchingEnergyVsCode( outputCodes, energyByCodeFemtojoules, p );
