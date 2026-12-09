function out = am_link(msg, cfg, mu, snrDb)

    % msg   : Message structure contain Mesaj, zaman, bant genişliği, güç
    % cfg   : System parameters
    % mu    : Modulation index
    % snrDb :
    % out   : AM system outputs

    t = msg.t; % takes from massage file time
    m = msg.m;  % takes from massage file. Accel data

fc = cfg.fc; % carrier frequency
Ac = cfg.Ac; % carrier amplitude

% AM modulation
txRaw = Ac*(1 + mu*m).*cos(2*pi*fc*t);

% Normalize signal power to 1 for fair comparison for example if ASK and AM
% modulation transmitted power not equal while comparing snr it might be
% lead to some misunderstandings. so that set power 1
Ptx = mean(txRaw.^2); 
scale = 1/sqrt(Ptx);   
tx = txRaw*scale;     

% Add channel noise and our new function is rx
[rx, ch] = add_awgn(tx, snrDb); 

% takes frequancy between fm+fc fc-fm 
rxBpf = manual_filter(rx, 'bpf', cfg.bpfRangeHz, cfg.FsSim); % remove noise with ideal filter ( noise create infinite bw so easy to calculation we remove them)

% demodülasyon

% Ideal diode - half-wave rectification

rect = zeros(1,length(rxBpf));

for n = 1:length(rxBpf)

    if rxBpf(n) > 0 % pozitif kısımları geçiriyor
        rect(n) = rxBpf(n);
    else
        rect(n) = 0; % negatif kısımları kırpıyor
    end

end

env = manual_filter(rect, 'lpf', cfg.lpfCutHz, cfg.FsSim); % cos(2pifc) burdan geçemiyor high frequancy olduğu için
envDC = env - mean(env); % env = sabit * sinyalin olduğu kısım + sabit burda mean valuesı bu sabitd değer çıkar bundan kurtalmaya çalışırz in the end coefficient * mt if we devide coefficient we got pure mt


carrier = cos(2*pi*fc*t);
Kd = mean(max(carrier,0)); % bu diyottan sonra bizim genlik değişiyor -1 ler olmadığı için burda 1 olan bir cosün ortalama genliğini hesaplıyoruz.

mHat = envDC / (Kd*scale*Ac*mu); % recovered m(t)


% outputs
out.tTx = t;
out.txRaw = txRaw;
out.tx = tx;
out.rx = rx;
out.rxBpf = rxBpf;
out.env = env;
out.mHat = mHat;

out.mu = mu;
out.scale = scale;
out.targetSnrDb = ch.targetSnrDb;
out.realizedSnrDb = ch.realizedSnrDb;
out.delaySamples = 0;

end