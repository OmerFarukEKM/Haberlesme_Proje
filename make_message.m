% Make a massage signal we assumed as imu data
function msg = make_message(cfg)

    t = (0:cfg.N-1) / cfg.FsSim;
    m = 0.5*cos(2*pi*2*t) + 0.3*cos(2*pi*5*t) + 0.2*cos(2*pi*10*t);

     
    Bm = 10; % Message bandwidth We choose that value based on message's max frequency 
    Pm = mean(m.^2); % power

    msg.t = t;
    msg.m = m;
    msg.Bm = Bm;
    msg.Pm = Pm;

end