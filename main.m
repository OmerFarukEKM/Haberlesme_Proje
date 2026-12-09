clear; clc; close all;

% Joint parameters and random number seed
cfg = config();
rng(cfg.seed);

% Generating joint IMU message signal
msg = make_message(cfg);

% Unit tests without noise
ookInf  = ask_link(msg, cfg, 2, inf);
ask4Inf = ask_link(msg, cfg, 4, inf);

berOokInf  = calc_ber(ookInf.txBits,  ookInf.rxBits);
ber4AskInf = calc_ber(ask4Inf.txBits, ask4Inf.rxBits);

[nmseOokInf,  snrOokInf]  = calc_nmse(msg.m, ookInf.mHat,  cfg.validIdx);
[nmse4AskInf, snr4AskInf] = calc_nmse(msg.m, ask4Inf.mHat, cfg.validIdx);

adcIdx    = 1 : (cfg.FsSim / cfg.FsADC) : cfg.N;
adcSqnrDb = 10 * log10(mean(msg.m(adcIdx).^2) / mean((msg.m(adcIdx) - ookInf.mQuant).^2));

fprintf('ASK Unit Test Without Noise (snrDb = inf) \n');
fprintf('ADC  : 6-bit Quantization SQNR = %.2f dB\n', adcSqnrDb);
fprintf('OOK  : BER = %g (%s), idxMatch = %d, Output SNR = %.2f dB\n', ...
    berOokInf.ber, berOokInf.label, all(ookInf.txIdx == ookInf.rxIdx), snrOokInf);
fprintf('4ASK : BER = %g (%s), idxMatch = %d, Output SNR = %.2f dB\n\n', ...
    ber4AskInf.ber, ber4AskInf.label, all(ask4Inf.txIdx == ask4Inf.rxIdx), snr4AskInf);

% Joint SNR Scan and Monte Carlo Loop
nSnr = length(cfg.snrList);
nMu  = length(cfg.muList);

ookBer      = zeros(1, nSnr);
ookErr      = zeros(1, nSnr);
ookBitsTot  = zeros(1, nSnr);
ookLabel    = cell(1, nSnr);
ookNmse     = zeros(1, nSnr);
ookSnrOut   = zeros(1, nSnr);

ask4Ber     = zeros(1, nSnr);
ask4Err     = zeros(1, nSnr);
ask4BitsTot = zeros(1, nSnr);
ask4Label   = cell(1, nSnr);
ask4Nmse    = zeros(1, nSnr);
ask4SnrOut  = zeros(1, nSnr);

amNmse      = zeros(nMu, nSnr);
amSnrOut    = zeros(nMu, nSnr);

demoSnrDb = 0;
amDemoSnr = -5;

fprintf('MONTE CARLO SNR SCAN (%d repeat/SNR) \n', cfg.mcRuns);
fprintf('%7s | %14s | %10s | %14s | %10s\n', ...
    'SNR(dB)', 'OOK BER', 'OOK SNRout', '4ASK BER', '4ASK SNRout');

for s = 1:nSnr
    snrDb = cfg.snrList(s);

    % OOK
    txBitsAll = [];
    rxBitsAll = [];
    nmseSum   = 0;
    for r = 1:cfg.mcRuns
        out = ask_link(msg, cfg, 2, snrDb);
        txBitsAll = [txBitsAll, out.txBits];
        rxBitsAll = [rxBitsAll, out.rxBits];
        nmseVal   = calc_nmse(msg.m, out.mHat, cfg.validIdx);
        nmseSum   = nmseSum + nmseVal;
        if snrDb == demoSnrDb && r == 1
            res.askDemo.ook = out;
        end
    end
    bRes = calc_ber(txBitsAll, rxBitsAll);
    ookBer(s)     = bRes.ber;
    ookErr(s)     = bRes.nErr;
    ookBitsTot(s) = bRes.nBits;
    ookLabel{s}   = bRes.label;
    ookNmse(s)    = nmseSum / cfg.mcRuns;
    ookSnrOut(s)  = -10 * log10(ookNmse(s));

    % 4ASK
    txBitsAll = [];
    rxBitsAll = [];
    nmseSum   = 0;
    for r = 1:cfg.mcRuns
        out = ask_link(msg, cfg, 4, snrDb);
        txBitsAll = [txBitsAll, out.txBits];
        rxBitsAll = [rxBitsAll, out.rxBits];
        nmseVal   = calc_nmse(msg.m, out.mHat, cfg.validIdx);
        nmseSum   = nmseSum + nmseVal;
        if snrDb == demoSnrDb && r == 1
            res.askDemo.ask4 = out;
        end
    end
    bRes = calc_ber(txBitsAll, rxBitsAll);
    ask4Ber(s)     = bRes.ber;
    ask4Err(s)     = bRes.nErr;
    ask4BitsTot(s) = bRes.nBits;
    ask4Label{s}   = bRes.label;
    ask4Nmse(s)    = nmseSum / cfg.mcRuns;
    ask4SnrOut(s)  = -10 * log10(ask4Nmse(s));

    % Conventionaal AM
    for k = 1:nMu
        mu = cfg.muList(k);
        nmseSum = 0;
        for r = 1:cfg.mcRuns
            outAm = am_link(msg, cfg, mu, snrDb);
            nmseVal = calc_nmse(msg.m, outAm.mHat, cfg.validIdx);
            nmseSum = nmseSum + nmseVal;
            if snrDb == amDemoSnr && k == 2 && r == 1
                res.amDemo.noisy = outAm;
            end
        end
        amNmse(k, s)   = nmseSum / cfg.mcRuns;
        amSnrOut(k, s) = -10 * log10(amNmse(k, s));
    end

    fprintf('%7.1f | %6.4f (%6s) | %7.2f dB | %6.4f (%6s) | %7.2f dB\n', ...
        snrDb, ookBer(s), ookLabel{s}, ookSnrOut(s), ask4Ber(s), ask4Label{s}, ask4SnrOut(s));
end

res.msg           = msg;
res.snrList       = cfg.snrList;
res.askInf.ook    = ookInf;
res.askInf.ask4   = ask4Inf;
res.askInf.snrOutDb  = snrOokInf;
res.askInf.adcSqnrDb = adcSqnrDb;

res.ook.ber      = ookBer;
res.ook.nErr     = ookErr;
res.ook.nBits    = ookBitsTot;
res.ook.label    = ookLabel;
res.ook.nmse     = ookNmse;
res.ook.snrOutDb = ookSnrOut;

res.ask4.ber      = ask4Ber;
res.ask4.nErr     = ask4Err;
res.ask4.nBits    = ask4BitsTot;
res.ask4.label    = ask4Label;
res.ask4.nmse     = ask4Nmse;
res.ask4.snrOutDb = ask4SnrOut;

res.am.muList   = cfg.muList;
res.am.nmse     = amNmse;
res.am.snrOutDb = amSnrOut;
res.amDemo.inf  = am_link(msg, cfg, 0.6, inf);
res.amDemo.over = am_link(msg, cfg, cfg.muOver, inf);

% Call plot functions
plot_ask_results(res, cfg);
plot_am_spectrum(res, cfg);
plot_comparison(res, cfg);
