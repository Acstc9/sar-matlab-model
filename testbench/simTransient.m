p = configTransient();
capacitorArray = synthesizeCDAC( p );
sarADC = selectSarADC( p );
[binaryCode, switchingEnergyFemtojoules, transient] = sarADC( capacitorArray, p, p.inputVolts );
plotTransient( transient, switchingEnergyFemtojoules, p );
