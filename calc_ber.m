function res = calc_ber(txBits, rxBits)

    txBits = txBits(:).';
    rxBits = rxBits(:).';

    nBits = length(txBits);
    nErr  = sum(txBits ~= rxBits);
    ber   = nErr / nBits;

    res.nErr  = nErr;
    res.nBits = nBits;
    res.ber   = ber;
    res.label = sprintf('%d/%d', nErr, nBits);

end
