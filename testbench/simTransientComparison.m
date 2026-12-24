p = configTransientComparison();
schemeCount = numel( p.switchingScheme );
binaryCodes = nan( schemeCount, p.resolutionBits );
switchingEnergyFemtojoules = nan( schemeCount, 1 );
transients = cell( 1, schemeCount );

schemeParameters = p;
for iScheme = 1 : schemeCount
  schemeParameters.switchingScheme = p.switchingScheme( iScheme );
  capacitorArray = synthesizeCDAC( schemeParameters );
  sarADC = selectSarADC( schemeParameters );
  [binaryCodes( iScheme, : ), switchingEnergyFemtojoules( iScheme ), transients{ iScheme }] = sarADC( capacitorArray, schemeParameters, p.inputVolts );
end

plotTransientComparison( [transients{:}], switchingEnergyFemtojoules, p );
