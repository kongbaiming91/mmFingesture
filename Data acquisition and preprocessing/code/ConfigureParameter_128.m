function cfgOut = ConfigureParameter_128()
%CONFIGUREPARAMETER_128 Return TI IWR-1443 77 GHz FMCW radar parameters.
%
%   Configuration matches the mmFingesture acquisition setup (3 TX, 4 RX
%   TDM-MIMO, 256 ADC samples/chirp, 128 chirp loops/frame, 80 ms frame period).

    cfgOut.ADCNum    = 256;          % ADC samples per chirp
    cfgOut.ChirpNum  = 128;          % Chirp loops per frame (128 * 3 TX = 384 total chirps)

    % FMCW waveform parameters
    cfgOut.startFreq = 77e9;         % Start frequency (Hz)
    cfgOut.fs        = 5e6;          % ADC sampling rate (Hz)
    cfgOut.Ramptime  = 60e-6;        % Ramp end time (s)
    cfgOut.Idletime  = 100e-6;       % Idle time (s)
    cfgOut.Slope     = 64.985e12;    % Frequency slope (Hz/s)
    cfgOut.validB    = (cfgOut.ADCNum / cfgOut.fs) * cfgOut.Slope; % Effective ADC bandwidth (~3327.23 MHz)
    cfgOut.totalB    = cfgOut.Ramptime * cfgOut.Slope;             % Total sweep bandwidth (3899.10 MHz)
    cfgOut.Tc        = cfgOut.Idletime + cfgOut.Ramptime;          % Single-chirp period (s)
    cfgOut.ValidTc   = cfgOut.ADCNum / cfgOut.fs;                  % Active ADC sampling window (s)
    cfgOut.fc        = cfgOut.startFreq + cfgOut.totalB / 2;       % Center carrier frequency (Hz)

    % MIMO and frame timing
    cfgOut.numTx     = 3;            % Number of TX antennas
    cfgOut.numRx     = 4;            % Number of RX antennas
    cfgOut.prf       = 80e-3;        % Frame period (80 ms, i.e., 12.5 Hz)
end
