% NMSE: Normalized Mean Square Error PE/PM
function [nmse, snrOutDb] = calc_nmse(m,mHat,validIdx)

m = m(validIdx);
mHat = mHat(validIdx);

N = length(m);

e = m - mHat;

Pe = sum(e.^2)/N;
Pm = sum(m.^2)/N;

nmse = Pe/Pm;

snrOutDb = 10*log10(Pm/Pe);

end