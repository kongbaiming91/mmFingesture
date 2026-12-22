function RDM = fft_2D(data, n_samples, n_chirps, ant)
%FFT_2D Static clutter suppression (VMC + MTI) and 2D Doppler-FFT.
%
%   Applies Vector Mean Cancellation (VMC), a first-order Moving Target
%   Indicator (MTI) filter [0.85, -0.85], Kaiser windowing, and a centered
%   128-point Doppler-FFT along the slow-time chirp dimension.

    doppler_win = kaiser(n_chirps, 8);

    % 1. Vector Mean Cancellation (VMC) along slow-time chirps
    for a = 1:ant
        for r = 1:n_samples
            seq          = squeeze(data(r, :, a));
            data(r, :, a) = seq - mean(seq);
        end
    end

    % 2. First-order MTI high-pass clutter filter
    mti_coeff = [0.85, -0.85];
    for vc = 1:ant
        data(:, :, vc) = filter(mti_coeff, 1, data(:, :, vc), [], 2);
    end

    % 3. Windowed Doppler-FFT with zero-Doppler shift to center
    for n = 1:ant
        for k = 1:n_samples
            temp          = data(k, :, n) .* doppler_win';
            data(k, :, n) = fftshift(fft(temp, n_chirps)) * 4 / n_samples;
        end
    end
    RDM = data;
end
