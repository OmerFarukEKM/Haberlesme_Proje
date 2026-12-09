function plot_am_spectrum(res, cfg)

msg = res.msg;

amInf = res.amDemo.inf;
amNoisy = res.amDemo.noisy;
amOver = res.amDemo.over;

figure(1);
clf;
set(gcf,'Color','w');

subplot(3,2,1);
plot(msg.t,msg.m,'b','LineWidth',1.2);
title('Original Message');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(3,2,2);
plot(amInf.tTx,amInf.tx);
xlim([0 0.35]);
title('AM Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(3,2,3);
plot(amNoisy.tTx,amNoisy.rx);
xlim([0 0.35]);
title('Received AM Signal (-5 dB)');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(3,2,4);
plot(amNoisy.tTx,amNoisy.env,'b','LineWidth',1.2);
title('Envelope Detector Output (-5 dB)');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(3,2,5);
plot(msg.t,msg.m,'b','LineWidth',1.5);
hold on;
plot(amInf.tTx,amInf.mHat,'g--','LineWidth',1.2);
plot(amNoisy.tTx,amNoisy.mHat,'r','LineWidth',1.2);
hold off;
title('Recovered Message');
legend('Original','Noise-Free','-5 dB','Location','best');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(3,2,6);
plot(msg.t,msg.m,'b','LineWidth',1.5);
hold on;
plot(amOver.tTx,amOver.mHat,'r--','LineWidth',1.2);
hold off;
title('Overmodulation (\mu = 2)');
legend('Original','Recovered','Location','best');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

sgtitle('Conventional AM Modulation and Demodulation');

Fs = cfg.FsSim;
fMax = Fs/2;

spAM = manual_dft(amInf.tx,Fs,fMax); % Bu sefer AM için txRaw değil, tx eşit güçte olmaları için
spOOK = manual_dft(res.askInf.ook.tx,Fs,fMax);
sp4ASK = manual_dft(res.askInf.ask4.tx,Fs,fMax);

spNoisy = manual_dft(amNoisy.rx,Fs,fMax);

figure(3);
clf;
set(gcf,'Color','w');

subplot(3,2,1);
stem(spAM.f,spAM.amp1Sided,'b');
xline(spAM.fLow,'r--');
xline(spAM.fHigh,'r--');
xlim([cfg.fc-30 cfg.fc+30]);
title(sprintf('AM Spectrum - BW99 = %.0f Hz',spAM.bw99Hz));
xlabel('Frequency (Hz)');
ylabel('Amplitude');
grid on;

subplot(3,2,2);
plot(spOOK.f,spOOK.amp1Sided,'b');
xline(spOOK.fLow,'r--');
xline(spOOK.fHigh,'r--');
xlim([0 Fs/2]);
title(sprintf('OOK Spectrum - BW99 = %.0f Hz',spOOK.bw99Hz));
xlabel('Frequency (Hz)');
ylabel('Amplitude');
grid on;

subplot(3,2,3);
plot(sp4ASK.f,sp4ASK.amp1Sided,'b');
xline(sp4ASK.fLow,'r--');
xline(sp4ASK.fHigh,'r--');
xlim([0 Fs/2]);
title(sprintf('4ASK Spectrum - BW99 = %.0f Hz',sp4ASK.bw99Hz));
xlabel('Frequency (Hz)');
ylabel('Amplitude');
grid on;

subplot(3,2,4);
plot(spNoisy.f,spNoisy.amp1Sided,'b');
xlim([0 Fs/2]);
title('Received AM Spectrum (-5 dB)');
xlabel('Frequency (Hz)');
ylabel('Amplitude');
grid on;

subplot(3,2,5);

plot(spAM.f,10*log10(spAM.psd1Sided + eps),'b');
hold on;
plot(spOOK.f,10*log10(spOOK.psd1Sided + eps),'r');
plot(sp4ASK.f,10*log10(sp4ASK.psd1Sided + eps),'g');
hold off;

title('PSD Comparison');
xlabel('Frequency (Hz)');
ylabel('PSD (dB/Hz)');
legend('AM','OOK','4ASK','Location','best');
xlim([0 Fs/2]);
ylim([-80 5]);
grid on;

subplot(3,2,6);

bandwidths = [spAM.bw99Hz spOOK.bw99Hz sp4ASK.bw99Hz];

bar(bandwidths);
set(gca,'XTick',1:3);
set(gca,'XTickLabel',{'AM','OOK','4ASK'});

for k = 1:length(bandwidths)

    text(k,bandwidths(k),sprintf('%.0f Hz',bandwidths(k)), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom');

end

ylim([0 1.15*max(bandwidths)]);

title('99% Occupied Bandwidth');
ylabel('Bandwidth (Hz)');
grid on;

sgtitle('Frequency Spectrum Comparison');


snrList = res.snrList;
muList = res.am.muList;

valid = ~isinf(snrList);

figure(4);
clf;
set(gcf,'Color','w');

subplot(1,2,1);

hold on;

for k = 1:length(muList)

    semilogy(snrList(valid),res.am.nmse(k,valid),'-o', ...
        'LineWidth',1.5, ...
        'DisplayName',sprintf('\\mu = %.1f',muList(k)));

end

hold off;

set(gca,'YScale','log');
title('NMSE vs Channel SNR');
xlabel('Channel SNR (dB)');
ylabel('NMSE');
legend('Location','best');
grid on;

subplot(1,2,2);

hold on;

for k = 1:length(muList)

    plot(snrList(valid),res.am.snrOutDb(k,valid),'-o', ...
        'LineWidth',1.5, ...
        'DisplayName',sprintf('\\mu = %.1f',muList(k)));

end

hold off;

title('Output SNR vs Channel SNR');
xlabel('Channel SNR (dB)');
ylabel('Output SNR (dB)');
legend('Location','best');
grid on;

sgtitle('Effect of AM Modulation Index on Performance');

end