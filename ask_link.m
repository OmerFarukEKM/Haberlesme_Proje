function out = ask_link(msg, cfg, M, snrDb)

    t = msg.t;
    m = msg.m;
    N = cfg.N;

    % ADC sampling and 6-bit PCM
    samplesPerAdc = cfg.FsSim / cfg.FsADC;     
    adcIdx = 1 : samplesPerAdc : N;             
    nAdc = length(adcIdx);
    mSamples = m(adcIdx);

    L = 2^cfg.nb;                               
    delta = 2 / L;                             

    qIdx = floor((mSamples + 1) / delta);
    qIdx(qIdx < 0) = 0;
    qIdx(qIdx > L - 1) = L - 1;
    mQuant = -1 + (qIdx + 0.5) * delta;

    % Generating 6-bit binary PCM series
    txBits = zeros(1, nAdc * cfg.nb);
    for k = 1:nAdc
        val = qIdx(k);
        for b = 1:cfg.nb
            txBits((k - 1) * cfg.nb + b) = mod(floor(val / 2^(cfg.nb - b)), 2);
        end
    end

    % Symbol Equivalent
    if M == 2
        kBits = 1;
        levelsBase = [0, 1];
        txIdx = txBits + 1;
    elseif M == 4
        kBits = 2;
        levelsBase = [0, 1/3, 2/3, 1];
        grayTable = [0 0; 0 1; 1 1; 1 0];      
        nSym = length(txBits) / 2;
        txIdx = zeros(1, nSym);
        for i = 1:nSym
            b1 = txBits(2*i - 1);
            b2 = txBits(2*i);
            if b1 == 0 && b2 == 0
                txIdx(i) = 1;
            elseif b1 == 0 && b2 == 1
                txIdx(i) = 2;
            elseif b1 == 1 && b2 == 1
                txIdx(i) = 3;
            else
                txIdx(i) = 4;
            end
        end
    end

    nSym = length(txIdx);
    sps = N / nSym;                             

    % ASK modulation and Power scaling
    txRaw = zeros(1, N);
    for i = 1:nSym
        idx = (i - 1) * sps + (1:sps);
        txRaw(idx) = levelsBase(txIdx(i)) * cos(2 * pi * cfg.fc * t(idx));
    end

    scale = 1 / sqrt(mean(txRaw.^2));
    tx = scale * txRaw;
    levels = scale * levelsBase;

    % Manual AWGN channel
    [rx, ch] = add_awgn(tx, snrDb);

    % Synchron correlator demodulation and Midpoint threshold 
    decStat = zeros(1, nSym);
    for i = 1:nSym
        idx = (i - 1) * sps + (1:sps);
        ref = cos(2 * pi * cfg.fc * t(idx));
        decStat(i) = (2 / sps) * sum(rx(idx) .* ref);
    end

    thresholds = 0.5 * (levels(1:end-1) + levels(2:end));

    rxIdx = zeros(1, nSym);
    for i = 1:nSym
        rxIdx(i) = 1 + sum(decStat(i) >= thresholds);
    end

    % Bit recovery
    rxBits = zeros(1, nSym * kBits);
    if M == 2
        rxBits = rxIdx - 1;
    else
        for i = 1:nSym
            rxBits(2*i - 1 : 2*i) = grayTable(rxIdx(i), :);
        end
    end

    % PCM Solve and Manual DAC 
    weights = 2.^(cfg.nb - 1 : -1 : 0);
    rxQIdx = zeros(1, nAdc);
    for k = 1:nAdc
        bitsK = rxBits((k - 1) * cfg.nb + (1:cfg.nb));
        rxQIdx(k) = sum(bitsK .* weights);
    end
    rxSamples = -1 + (rxQIdx + 0.5) * delta;

    dacIn = zeros(1, N);
    dacIn(adcIdx) = rxSamples * samplesPerAdc;
mHat = manual_filter(dacIn, 'lpf', cfg.lpfCutHz, cfg.FsSim, cfg.FsADC / 2);

    out.tTx           = t;
    out.tx            = tx;
    out.rx            = rx;
    out.mHat          = mHat;
    out.scale         = scale;
    out.targetSnrDb   = ch.targetSnrDb;
    out.realizedSnrDb = ch.realizedSnrDb;
    out.delaySamples  = 0;

    out.M             = M;
    out.txBits        = txBits;
    out.rxBits        = rxBits;
    out.decStat       = decStat;
    out.thresholds    = thresholds;
    out.levels        = levels;
    out.txIdx         = txIdx;
    out.rxIdx         = rxIdx;
    out.mQuant        = mQuant;

end
