% Bizim yol haritamızda Butterworth filtre seçilmiş. Bunun avantajları şunlar:
%- Gerçek dünyadaki filtre davranışına daha yakın.
%- Basit bir for döngüsüyle gerçekleştirilebilir.
%- Hesaplama maliyeti düşük.
%- Arda'nın DAC işlemlerinde de kullanılabilir.
% Biz Butterworth filtremizi analog olarak tanımladık
% Ancak MATLAB'da elimizde sürekli bir sinyal değil, 7200 adet örnek var.
% Bu nedenle analog transfer fonksiyonunu dijital transfer fonksiyonuna dönüştürüyoruz.
% Bilinear Transform, analog filtrenin davranışını dijital ortama aktarmamızı sağlıyor. Frekans eksenini doğrusal olmayan biçimde dönüştürdüğü için birebir aynı cevap oluşmuyor; ancak kesim frekansını uygun bir düzeltmeyle koruyabiliyoruz.
% s domenin z domemine geçince ayrık oluyor sürekli değil artık


%  İkinci dereceden Butterworth alçak geçiren filtrenin analog transfer fonksiyonu \(H(s)\), MATLAB ortamında ayrık zamanlı sinyallere uygulanabilmesi için Bilinear Transform kullanılarak \(H(z)\) biçimine dönüştürülür. Dönüşüm sırasında oluşan frekans kaymasını düzeltmek ve istenen kesim frekansını korumak için prewarping işlemi uygulanır. Elde edilen transfer fonksiyonunun parantezleri açılır, aynı derecedeki terimler gruplandırılır ve paydanın ilk katsayısı 1 olacak şekilde normalizasyon yapılır. Böylece \(b_0,b_1,b_2\) giriş katsayıları ve \(a_1,a_2\) geri besleme katsayıları elde edilir. Bu katsayılar fark denkleminde kullanılarak mevcut ve önceki giriş örnekleri ile önceki çıkış örneklerinden yeni çıkış örneği hesaplanır. Böylece hazır MATLAB filtre fonksiyonlarına ihtiyaç duyulmadan manuel filtreleme gerçekleştirilir.
function y = manual_filter(x, type, fSpec, Fs)

% x     : Input signals
% type  : Filter type ('lpf' or 'bpf')
% fSpec : Cutoff frequency or frequency range (Hz)
% Fs    : Sampling frequency (Hz)
% y     : Filtered output signal

if strcmp(type, 'lpf') % check filter type if lp filter go into that loop

    fc = fSpec;

    K = tan(pi*fc/Fs); % Analog filtreden dijital filtreye geçerken frekans ekseninde bir kayma oluşuyor. tan kullanarak bu kaymayı kesim frekansında düzeltiyoruz. Bu işleme prewarping deniyor.
    D = 1 + sqrt(2)*K + K^2;

    b0 = K^2/D;arda
    b1 = 2*K^2/D;
    b2 = K^2/D;

    a1 = 2*(K^2-1)/D;
    a2 = (1-sqrt(2)*K+K^2)/D;

elseif strcmp(type, 'bpf')

    f1 = fSpec(1); % lower cut off
    f2 = fSpec(2); % uper cut off

    K1 = tan(pi*f1/Fs);
    K2 = tan(pi*f2/Fs);

    BW = K2 - K1; % new bantwith
    K0 = sqrt(K1*K2); %new frequency 0

    D = 1 + BW + K0^2;

    b0 = BW/D;
    b1 = 0;
    b2 = -BW/D;

    a1 = 2*(K0^2-1)/D;
    a2 = (1-BW+K0^2)/D;

end

N = length(x); % input data lenght

for k = 1:2

    y = zeros(1,N); % all zero intial condition

    y(1) = b0*x(1);
    y(2) = b0*x(2) + b1*x(1) - a1*y(1);

    % Apply filter difference equation
    for n = 3:N % we started at 3 because y needs values t-1 an t-2 and we dont have those values

        y(n) = b0*x(n) + b1*x(n-1) + b2*x(n-2) - a1*y(n-1) - a2*y(n-2);

    end

    x = y(N:-1:1);

end

y = x; % iki kere filtrelerdik çünkü pl de de görmüştük filtreleme kaymaya neden olurdu biri + biri - kayma yaptırıp aynı fazı yakalıyor


end