function [label, scheme, bridge] = cdacLabel( p )
  if p.switchingScheme == "mcs" || p.switchingScheme == "imcs"
    scheme = char( upper( p.switchingScheme ) );
    bridge = sprintf( 'Bridge CDAC (1 direct + %d+%d)', p.msbBitCount - 1, p.lsbBitCount );
  elseif p.switchingScheme == "split"
    scheme = 'Split-Capacitor';
    bridge = '';
  else
    scheme = 'Conventional';
    bridge = sprintf( 'Bridge CDAC (%d+%d)', p.msbBitCount, p.lsbBitCount );
  end
  array = 'Binary CDAC';
  if p.cdacType == "bridge"
    array = bridge;
  end
  label = [ 'Single-Ended  |  ', scheme, '  |  ', array ];
end
