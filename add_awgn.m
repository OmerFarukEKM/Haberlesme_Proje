function [rx, ch] = add_awgn(tx, snrDb)

    Ptx = mean(tx.^2);

    if isinf(snrDb)
        rx = tx;
        noiseVar = 0;
        realizedSnrDb = inf;
    else
        noiseVar = Ptx / (10^(snrDb / 10));
        noise = sqrt(noiseVar) * randn(size(tx));
        rx = tx + noise;
        realizedSnrDb = 10 * log10(Ptx / mean(noise.^2));
    end

    ch.targetSnrDb   = snrDb;
    ch.realizedSnrDb = realizedSnrDb;
    ch.txPower       = Ptx;
    ch.noiseVar      = noiseVar;

end
