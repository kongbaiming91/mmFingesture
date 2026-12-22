function ret = readDCA1000(adcData, samplesPerChirp, chirpsPerTx)
%READDCA1000 Parse raw int16 DCA1000 binary stream into per-TX complex radar cubes.
%
%   Inputs:
%     adcData         - 1D int16 vector read from raw DCA1000 .bin file
%     samplesPerChirp - ADC samples per chirp (default: 256)
%     chirpsPerTx     - Chirp loops per frame per TX (default: 128)
%
%   Output:
%     ret             - 1 x 3 cell array; each cell has size
%                       [samplesPerChirp, chirpsPerTx, 4, numFrames] (complex)

    numLanes = 4;   % DCA1000 LVDS lane count
    n_Tx     = 3;   % Number of TDM-MIMO TX antennas
    n_Rx     = 4;   % Number of RX antennas

    % Stage-1 invalid data check: discard any incomplete trailing frame
    samplesPerFrame = samplesPerChirp * chirpsPerTx * n_Tx * n_Rx * 2;
    numFrames       = floor(length(adcData) / samplesPerFrame);
    adcData         = adcData(1 : numFrames * samplesPerFrame);
    fprintf('[readDCA1000] Detected %d complete frames (%d int16 values/frame).\n', ...
            numFrames, samplesPerFrame);

    frameData = reshape(adcData, samplesPerFrame, numFrames);

    ret = cell(1, n_Tx);
    for tx = 1:n_Tx
        ret{tx} = zeros(samplesPerChirp, chirpsPerTx, n_Rx, numFrames, 'like', complex(1));
    end

    for f = 1:numFrames
        % Reconstruct complex I/Q samples: [Rx, samplesPerChirp, chirpsPerTx * n_Tx]
        complexFrame = reshape(frameData(:, f), numLanes * 2, []);
        complexFrame = complexFrame(1:numLanes, :) + 1j * complexFrame(numLanes+1:end, :);
        complexFrame = reshape(complexFrame, n_Rx, samplesPerChirp, []);

        % Demultiplex TDM-MIMO TX chirps -> [samplesPerChirp, chirpsPerTx, n_Rx]
        for tx = 1:n_Tx
            chirpIdx = tx : n_Tx : size(complexFrame, 3);
            ret{tx}(:, :, :, f) = permute(complexFrame(:, :, chirpIdx), [2, 3, 1]);
        end
    end
end
