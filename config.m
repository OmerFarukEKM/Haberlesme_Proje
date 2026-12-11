function cfg = config()

    % For continuos time simulation
    cfg.FsSim = 7200;                    
    cfg.T     = 1;                     
    cfg.N     = cfg.FsSim * cfg.T;      

    % Carrier parameters
    cfg.fc    = 720;   
    cfg.Ac = 1;
    % ADC / PCM parameters
    cfg.FsADC = 40;                     
    cfg.nb    = 6;                       
    cfg.Rb    = cfg.FsADC * cfg.nb;      

    % Conational AM parameters
    cfg.muList = [0.3 0.6 0.9 2.0];      
    %cfg.muOver = 1.4;    
    cfg.muOver = 2;                      

    % Channel SNR and Monte Carlo parameters
    cfg.snrList = [-15, -10, -5, -2.5, 0, 2.5, 5, 10]; 
    cfg.mcRuns  = 50;                   
    cfg.seed    = 3131;                

    % Valid time interval to erase filter edge effects 
    cfg.validRange = [0.05, 0.95];       
    idxStart       = round(cfg.validRange(1) * cfg.FsSim) + 1;
    idxEnd         = round(cfg.validRange(2) * cfg.FsSim) + 1;
    cfg.validIdx   = idxStart:idxEnd;   

    % Manual filter paramaters
    cfg.lpfCutHz   = 20;                 
    cfg.bpfRangeHz = [695, 745];   

end
