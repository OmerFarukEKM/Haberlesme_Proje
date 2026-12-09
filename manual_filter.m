function y = manual_filter(x, type, fSpec, Fs)

    % x     : Input signal
    % type  : Filter type ('lpf' or 'bpf')
    % fSpec : Cutoff frequency or frequency range (Hz)
    % Fs    : Sampling frequency (Hz)
    % y     : Filtered output signal

    N = length(x);
    t = (0:N-1)/Fs;
    df = Fs/N; % frequancy resulation

    if strcmp(type, 'lpf') % check filter type if lp filter go into that loop

        f = -fSpec:df:fSpec;

    elseif strcmp(type, 'bpf')

        f1 = fSpec(1);
        f2 = fSpec(2);

        f = [-f2:df:-f1, f1:df:f2];

    end

   y = zeros(1,N);

for k = 1:length(f)

    X = sum(x .* exp(-1j*2*pi*f(k)*t)); % ft

    H = 1; 
    Y = X * H; % filtering

    y = y + (Y/N)*exp(1j*2*pi*f(k)*t); % ift

end

y = real(y);

end

