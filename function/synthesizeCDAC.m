function capacitorArray = synthesizeCDAC( p )
  switchedBitCount = p.resolutionBits;
  if p.switchingScheme == "mcs" || p.switchingScheme == "imcs"
    switchedBitCount = p.resolutionBits - 1;
  end

  switch p.cdacType
    case "binary"
      capacitorArray = synthesizeBinaryCDAC( p, switchedBitCount );
    case "bridge"
      capacitorArray = synthesizeBridgeCDAC( p, switchedBitCount );
  end
end
