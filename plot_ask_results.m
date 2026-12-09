function plot_ask_results(res, cfg)

    msg  = res.msg;
    ook  = res.askDemo.ook;
    ask4 = res.askDemo.ask4;

    % ASK Time Domain 
    f2 = figure('Name', 'Fig. 2 - ASK Time Domain', 'Position', [50, 50, 1100, 820], 'Color', 'w');
    if exist('theme', 'file') == 2
        theme(f2, 'light');
    end

    nBitsShow = 12;
    tEnd = nBitsShow / cfg.Rb;
    winIdx = msg.t <= tEnd;

    % Left side OOK 
    % OOK first 12 transmitted vs recovered bits
    subplot(4, 2, 1);
    stem(1:nBitsShow, ook.txBits(1:nBitsShow), 'b', 'LineWidth', 1.2); hold on;
    stem(1:nBitsShow, ook.rxBits(1:nBitsShow), 'r--', 'Marker', 'x', 'LineWidth', 1.0);
    ylim([-0.2, 1.3]); xlim([0.5, nBitsShow + 0.5]); grid on;
    title(sprintf('OOK (M=2) First %d Bit (SNR = %g dB)', nBitsShow, ook.targetSnrDb));
    ylabel('Bit'); legend('Transmitted', 'Recovered', 'Location', 'eastoutside');

    % OOK tx and noisy rx waveforms
    subplot(4, 2, 3);
    plot(msg.t(winIdx), ook.rx(winIdx), 'Color', [0.75, 0.75, 0.75]); hold on;
    plot(msg.t(winIdx), ook.tx(winIdx), 'b', 'LineWidth', 1.1);
    grid on; xlim([0, tEnd]);
    title('OOK Tranmitter (tx) & Receiver (rx)');
    ylabel('Magnitude'); legend('noisy rx', 'tx', 'Location', 'eastoutside');

    % OOK coherent corelator decision statistics and midpoint threshold
    subplot(4, 2, 5);
    plot(1:length(ook.decStat), ook.decStat, 'b.', 'MarkerSize', 8); hold on;
    for k = 1:length(ook.thresholds)
        yline(ook.thresholds(k), 'r--', 'LineWidth', 1.2);
    end
    grid on; xlim([1, length(ook.decStat)]);
    title('OOK Correlator Decision Statistic and Threshold');
    ylabel('Decision Statistics'); xlabel('Symbol Index');

    % OOK original message m(t) vs reconstructed DAC output mHat(t)
    subplot(4, 2, 7);
    plot(msg.t, msg.m, 'k', 'LineWidth', 1.3); hold on;
    plot(msg.t, ook.mHat, 'b--', 'LineWidth', 1.1);
    grid on; xlim([0, cfg.T]); ylim([-1.2, 1.2]);
    title('OOK Original Message m(t) vs Manuel DAC mHat(t)');
    xlabel('Time (s)'); ylabel('Magnitude'); legend('m(t)', 'mHat(t)', 'Location', 'eastoutside');

    % Right side 4ASK 
    % 4ASK first 12 transmitted vs recovered bits
    subplot(4, 2, 2);
    stem(1:nBitsShow, ask4.txBits(1:nBitsShow), 'b', 'LineWidth', 1.2); hold on;
    stem(1:nBitsShow, ask4.rxBits(1:nBitsShow), 'r--', 'Marker', 'x', 'LineWidth', 1.0);
    ylim([-0.2, 1.3]); xlim([0.5, nBitsShow + 0.5]); grid on;
    title(sprintf('4ASK (M=4) First %d Bit (SNR = %g dB)', nBitsShow, ask4.targetSnrDb));
    ylabel('Bit'); legend('Transmitted', 'Recovered', 'Location', 'eastoutside');

    % 4ASK tx and noisy rx waveforms
    subplot(4, 2, 4);
    plot(msg.t(winIdx), ask4.rx(winIdx), 'Color', [0.75, 0.75, 0.75]); hold on;
    plot(msg.t(winIdx), ask4.tx(winIdx), 'm', 'LineWidth', 1.1);
    grid on; xlim([0, tEnd]);
    title('4ASK Tranmitter tx & Receiver rx');
    ylabel('Magnitude'); legend('noisy rx', 'tx', 'Location', 'eastoutside');

    % 4ASK coherent correlator decision statistics and midpoint thresholds
    subplot(4, 2, 6);
    plot(1:length(ask4.decStat), ask4.decStat, 'm.', 'MarkerSize', 8); hold on;
    for k = 1:length(ask4.thresholds)
        yline(ask4.thresholds(k), 'r--', 'LineWidth', 1.2);
    end
    grid on; xlim([1, length(ask4.decStat)]);
    title('4ASK Correlator Decision Statistic and Threshold');
    ylabel('Decision Statistics'); xlabel('Symbol Index');

    % 4ASK original message m(t) vs reconstructed DAC output mHat(t)
    subplot(4, 2, 8);
    plot(msg.t, msg.m, 'k', 'LineWidth', 1.3); hold on;
    plot(msg.t, ask4.mHat, 'm--', 'LineWidth', 1.1);
    grid on; xlim([0, cfg.T]); ylim([-1.2, 1.2]);
    title('4ASK Original Message m(t) vs Manuel DAC mHat(t)');
    xlabel('Time (s)'); ylabel('Magnitude'); legend('m(t)', 'mHat(t)', 'Location', 'eastoutside');

    % OOK vs Gray-Coded 4ASK BER vs Channel SNR 
    f5 = figure('Name', 'Fig. 5 - OOK vs 4ASK BER', 'Position', [120, 120, 760, 500], 'Color', 'w');
    if exist('theme', 'file') == 2
        theme(f5, 'light');
    end

    snrGrid = linspace(min(res.snrList), max(res.snrList), 200);
    snrLin  = 10.^(snrGrid / 10);

    % Teorical Q(.) curves
    % OOK
    A2 = res.askInf.ook.scale;
    sps2 = cfg.N / cfg.Rb;
    berThOok = 0.5 * erfc((A2 / 2) ./ sqrt(2 ./ (sps2 * snrLin)) / sqrt(2));

    % Gray coded 4ASK
    A4 = res.askInf.ask4.scale;
    sps4 = cfg.N / (cfg.Rb / 2);
    berTh4Ask = (3 / 4) * 0.5 * erfc((A4 / 6) ./ sqrt(2 ./ (sps4 * snrLin)) / sqrt(2));

    idxOok  = res.ook.ber > 0;
    idx4Ask = res.ask4.ber > 0;

    semilogy(res.snrList(idxOok),  res.ook.ber(idxOok),   'bo-', 'LineWidth', 1.6, 'MarkerSize', 7); hold on;
    semilogy(res.snrList(idx4Ask), res.ask4.ber(idx4Ask), 'ms-', 'LineWidth', 1.6, 'MarkerSize', 7);
    semilogy(snrGrid, berThOok,  'b--', 'LineWidth', 1.2);
    semilogy(snrGrid, berTh4Ask, 'm--', 'LineWidth', 1.2);

    zeroLines = {};
    ookZeroIdx = find(res.ook.ber == 0);
    if ~isempty(ookZeroIdx)
        zeroLines{end+1} = sprintf('OOK %s (SNR >= %g dB)', ...
            res.ook.label{ookZeroIdx(1)}, res.snrList(ookZeroIdx(1)));
    end
    ask4ZeroIdx = find(res.ask4.ber == 0);
    if ~isempty(ask4ZeroIdx)
        zeroLines{end+1} = sprintf('4ASK %s (SNR >= %g dB)', ...
            res.ask4.label{ask4ZeroIdx(1)}, res.snrList(ask4ZeroIdx(1)));
    end
    if ~isempty(zeroLines)
        text(max(res.snrList) + 0.5, 2.2e-5, zeroLines, ...
            'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
            'FontSize', 8.5, 'BackgroundColor', 'w', 'EdgeColor', [0.5 0.5 0.5]);
    end

    grid on;
    ylim([1e-5, 1]);
    xlim([min(res.snrList) - 1, max(res.snrList) + 1]);
    xlabel('Joint Channel SNR (dB)');
    ylabel('Bit Error Ratio (BER)');
    title(sprintf('OOK vs Gray Coded 4ASK BER Performance (%d Monte Carlo, %d bit/SNR)', ...
        cfg.mcRuns, res.ook.nBits(1)));
    legend('OOK (Simulation)', '4ASK (Simulation)', 'OOK (Teorical Q)', '4ASK (Teorical Q)', ...
        'Location', 'southwest');

end
