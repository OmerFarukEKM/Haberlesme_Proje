function sp = manual_dft(x, Fs, fMax)
    % x    Input signal
    % Fs   Sampling frequency
    % fMax Maximum frequency to analyze
    % sp   Spectrum results
x = x(:).';
fMax = min(fMax,Fs/2);

N = length(x);
t = (0:N-1)/Fs;
df = Fs/N;

f = 0:df:fMax;

X = zeros(1,length(f));

for k = 1:length(f)

    X(k) = sum(x .* exp(-1j*2*pi*f(k)*t)); % dizi şeklinde alıp specturumu analyz edeceğiz

end

Ck = X/N;

amp1Sided = abs(Ck);
Pk = abs(Ck).^2;

for k = 1:length(f)

    if f(k) > 0 && f(k) < Fs/2

        amp1Sided(k) = 2*amp1Sided(k); % ft de yarıya düştüğü için bu işlem yapılıyor.
        Pk(k) = 2*Pk(k);

    end

end

totalPower = sum(Pk);
psd1Sided = Pk/df;

cumulativePower = 0;

for k = 1:length(f)

    cumulativePower = cumulativePower + Pk(k);

    if cumulativePower >= 0.005*totalPower
        fLow = f(k);
        break;
    end

end

cumulativePower = 0;

for k = 1:length(f)

    cumulativePower = cumulativePower + Pk(k);

    if cumulativePower >= 0.995*totalPower
        fHigh = f(k);
        break;
    end

end

bw99Hz = fHigh - fLow;

[~, idx] = max(amp1Sided);
carrierHz = f(idx);

sp.f = f;
sp.amp1Sided = amp1Sided;
sp.psd1Sided = psd1Sided;
sp.bw99Hz = bw99Hz;
sp.fLow = fLow;
sp.fHigh = fHigh;
sp.carrierHz = carrierHz;

end
