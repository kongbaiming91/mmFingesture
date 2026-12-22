function retVal = fft_1D(data_rxn, n_samples, n_chirps, ant)
%FFT_1D Apply DC mean subtraction, Taylor windowing, and 1D Range-FFT.
%
%   Inputs:
%     data_rxn  - Raw complex radar frame [n_samples, n_chirps, ant]
%     n_samples - Number of fast-time ADC samples (256)
%     n_chirps  - Number of slow-time chirps per TX (128)
%     ant       - Number of virtual channels (12)
%
%   Output:
%     retVal    - Complex Range-FFT cube [n_samples, n_chirps, ant]

    data      = zeros(n_samples, n_chirps, ant, 'like', complex(1));
    range_win = taylorwin(n_samples, 5, -70);

    % Remove static fast-time DC offset across chirps and antennas
    range_avg = mean(data_rxn, [2, 3]);
    data_rxn  = data_rxn - range_avg;

    for n = 1:ant
        for j = 1:n_chirps
            temp          = data_rxn(:, j, n) .* range_win;
            data(:, j, n) = fft(temp, n_samples) * 4 / n_samples;
        end
    end
    retVal = data;
end
