function plot_comparison(res, cfg)

snrList = res.snrList;

valid = ~isinf(snrList);

[~, idx] = min(abs(res.am.muList - 0.9));

amNmse = res.am.nmse(idx,:);
ookNmse = res.ook.nmse;
ask4Nmse = res.ask4.nmse;

amSnr = res.am.snrOutDb(idx,:);
ookSnr = res.ook.snrOutDb;
ask4Snr = res.ask4.snrOutDb;

figure(6);
clf;
set(gcf,'Color','w');

subplot(1,2,1);

semilogy(snrList(valid),amNmse(valid),'b-o','LineWidth',1.5);
hold on;
semilogy(snrList(valid),ookNmse(valid),'r-s','LineWidth',1.5);
semilogy(snrList(valid),ask4Nmse(valid),'g-^','LineWidth',1.5);
hold off;

title('NMSE Comparison');
xlabel('Channel SNR (dB)');
ylabel('NMSE');
legend('AM (\mu = 0.9)','OOK','4ASK','Location','best');
grid on;

subplot(1,2,2);

plot(snrList(valid),amSnr(valid),'b-o','LineWidth',1.5);
hold on;
plot(snrList(valid),ookSnr(valid),'r-s','LineWidth',1.5);
plot(snrList(valid),ask4Snr(valid),'g-^','LineWidth',1.5);

yline(res.askInf.snrOutDb, 'k--', 'Noise-Free ASK Reference', ...
    'HandleVisibility', 'off');

hold off;

title('Output SNR Comparison');
xlabel('Channel SNR (dB)');
ylabel('Output SNR (dB)');
legend('AM (\mu = 0.9)','OOK','4ASK','Location','best');
grid on;

sgtitle('AM, OOK and 4ASK Performance Comparison');

end
