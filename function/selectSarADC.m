function sarADC = selectSarADC( p )
  switch p.switchingScheme
    case "conventional"
      sarADC = @conventionalSarADC;
    case "split"
      sarADC = @splitCapacitorSarADC;
    case "mcs"
      sarADC = @mcsSarADC;
    case "imcs"
      sarADC = @imcsSarADC;
  end
end
