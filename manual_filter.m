function y = manual_filter(x, type, fSpec, Fs, nyquistHz)

    % x     : Input signal
    % type  : Filter type ('lpf' or 'bpf')
    % fSpec : Cutoff frequency or frequency range (Hz)
    % Fs    : Sampling frequency (Hz)
    % y     : Filtered output signal

    x = x(:).';

    N = length(x);
    t = (0:N-1)/Fs;
    df = Fs/N; % frequancy resulation

    f = (-floor(N/2):ceil(N/2)-1)*df;

    if strcmp(type, 'lpf') % check filter type if lp filter go into that loop

        f = f(abs(f) <= fSpec);

    elseif strcmp(type, 'bpf')

        f1 = fSpec(1);
        f2 = fSpec(2);

        f = f(abs(f) >= f1 & abs(f) <= f2);

    end

    y = zeros(1,N);

for k = 1:length(f)

    X = sum(x .* exp(-1j*2*pi*f(k)*t)); % ft

    H = 1;

    if nargin == 5
        if abs(abs(f(k))-nyquistHz) < 1e-9
            H = 0.5;
        end
    end

    Y = X * H; % filtering

    y = y + (Y/N)*exp(1j*2*pi*f(k)*t); % ift

end

y = real(y);

end
