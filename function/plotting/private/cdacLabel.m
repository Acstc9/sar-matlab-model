function label = cdacLabel( p )
  if p.cdacType == "bridge"
    label = sprintf( 'Bridge CDAC (%d+%d)', p.msbBitCount, p.lsbBitCount );
  else
    label = 'Binary-weighted CDAC';
  end
end
