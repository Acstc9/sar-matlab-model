function p = configTransient( p )
  arguments
    p = createADCParameters()
  end

  %% User settings
  p.inputVolts = 0.65 * p.vRef;
end
