EHM3131 Communication 1 - Final Project
Drone Telemetry: Binary/4ASK versus Conventional AM (Category 1)
Instructor: Liza Afeef
Group Members: Omer Faruk Ekim (23014059), Arda Dalmizrak (23014061)

1. REQUIREMENTS
- Tested MATLAB Version: MATLAB R2025b (compatible with R2024b and newer).
- Dependencies: None. No external MATLAB toolboxes or Simulink are required.
- Manual Implementation Rule: All signal processing blocks are implemented
  manually using basic MATLAB operations only.

2. REPRODUCIBILITY
- Random Seed: rng(3131) is set once at the beginning of main.m.
- Data Generation: All signals, simulation metrics, and figures are generated
  directly by main.m. No external .mat files, absolute paths, or internet
  downloads are required.

3. HOW TO RUN
1) Extract all .m files into a single folder and set it as the Current Folder
   in MATLAB.
2) Run the following command in the MATLAB Command Window:
       main
3) Execution outputs:
   - Command Window: Noiseless ASK unit test and the 50-run Monte Carlo SNR sweep
     table.
   - Figures 1 to 6 are generated and displayed automatically:
       Fig. 1 : AM time-domain waveforms and overmodulation (mu = 2.0)
       Fig. 2 : OOK and 4ASK time-domain chain (bits, tx/rx, correlator, mHat)
       Fig. 3 : Manual DFT one-sided spectra and 99% occupied bandwidth
       Fig. 4 : AM Output SNR / NMSE vs Channel SNR for mu = 0.3, 0.6, 0.9
       Fig. 5 : OOK vs Gray-coded 4ASK BER vs Channel SNR (+ theoretical Q)
       Fig. 6 : Joint comparison of AM (mu = 0.9), OOK, and 4ASK Output SNR/NMSE

4. FILE LIST (13 .m FILES)
- main.m               : Master script (unit tests, Monte Carlo sweep, plots)
- config.m             : Common system parameters, SNR list, validIdx, seed
- make_message.m       : Common synthetic drone IMU message signal m(t)
- add_awgn.m           : Manual AWGN channel (supports snrDb = inf)
- manual_filter.m      : Manual DFT/IDFT ideal zero-phase LPF and BPF
- am_link.m            : Conventional AM transmitter, pre-BPF, envelope receiver
- ask_link.m           : 40 Hz ADC, 6-bit PCM, OOK/4ASK, correlator, manual DAC
- manual_dft.m         : Manual DFT spectrum and 99% occupied bandwidth
- calc_nmse.m          : NMSE and Output SNR (dB) over validIdx [0.05, 0.95] s
- calc_ber.m           : Manual bit error counter and BER calculation
- plot_am_spectrum.m   : Generates Figures 1, 3, and 4
- plot_ask_results.m   : Generates Figures 2 and 5
- plot_comparison.m    : Generates Figure 6 (joint AM vs OOK vs 4ASK comparison)
