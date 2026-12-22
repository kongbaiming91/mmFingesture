function segments = preprocess_single_session(binFilePath, outputDir, backgroundMatPath, applyAdjustment)
%PREPROCESS_SINGLE_SESSION End-to-end preprocessing for one 10-repetition session.
%
%   Implements the complete mmFingesture preprocessing pipeline described in
%   Data_Preprocessing_Pipeline.pdf:
%     1) Raw DCA1000 binary parsing & incomplete-frame removal (readDCA1000)
%     2) 1D Range-FFT (fft_1D), 2D Doppler-FFT with VMC+MTI (fft_2D),
%        non-coherent channel integration (incoherent_accumulation),
%        and optional empty-scene background subtraction
%     3) 2D CA-CFAR micro-Doppler extraction (CFAR_2D)
%     4) Forward-backward Capon (MVDR) azimuth AoA estimation (-60:+1:+60 deg,
%        first 25 range bins) to form per-frame RAM and continuous ATM
%     5) Micro-Doppler quiescent-interval segmentation with two-stage gap
%        recovery (detectMicroDopplerIntervals)
%     6) Duration-based invalid segment removal (keeps 16..39 frames only)
%     7) Synchronous cross-modal slicing, symmetric angle padding (121->128),
%        and temporal alignment to T=25 frames (tail zero-padding / truncation)
%
%   Usage:
%     segments = preprocess_single_session('path/to/01_Raw_0.bin', 'out_dir');
%     segments = preprocess_single_session('path/to/01_Raw_0.bin', 'out_dir', ...
%                                          'background_128.mat', false);

    if nargin < 4 || isempty(applyAdjustment), applyAdjustment = false; end
    if nargin < 3, backgroundMatPath = ''; end
    if nargin < 2 || isempty(outputDir), outputDir = 'processed_session'; end

    if ~exist(outputDir, 'dir')
        mkdir(outputDir);
    end

    % 1. Load radar parameters and precompute 8-element ULA steering vectors
    cfgOut   = ConfigureParameter_128();
    ADCNum   = cfgOut.ADCNum;
    ChirpNum = cfgOut.ChirpNum;
    numTx    = cfgOut.numTx;
    numRx    = cfgOut.numRx;
    ant_num  = numTx * numRx;

    [num_vec, steering_vectors] = gen_steering_vec(60, 1, 8); % -60..+60 deg, 121 bins

    % Optional empty-scene background profile (256 x 128, dB scale)
    hasBackground = ~isempty(backgroundMatPath) && exist(backgroundMatPath, 'file') == 2;
    if hasBackground
        bgStruct = load(backgroundMatPath);
        backgroundMean_128 = bgStruct.backgroundMean_128;
    else
        backgroundMean_128 = 0;
    end

    % 2. Read raw int16 DCA1000 binary stream and verify frame integrity
    fid = fopen(binFilePath, 'rb');
    if fid == -1
        error('Unable to open raw binary file: %s', binFilePath);
    end
    rawInt16 = fread(fid, 'int16');
    fclose(fid);

    samplesPerFrame = ADCNum * ChirpNum * numTx * numRx * 2;
    totalFrames     = floor(length(rawInt16) / samplesPerFrame);
    if totalFrames == 0
        error('No complete radar frames found in file: %s', binFilePath);
    end
    adcData = readDCA1000(rawInt16, ADCNum, ChirpNum);

    % 3. Frame-by-frame signal processing (Range-FFT, Doppler-FFT, CFAR, Capon AoA)
    numRangeROI = 25;   % First 25 range bins (0..1.13 m at 4.51 cm resolution)
    numAntAoA   = 8;    % 8-element virtual azimuth ULA

    allRDM          = cell(1, totalFrames);
    allRAM          = cell(1, totalFrames);
    microDopplerRaw = zeros(totalFrames, ChirpNum);
    atmRaw          = zeros(totalFrames, num_vec);

    for f = 1:totalFrames
        data12 = zeros(ADCNum, ChirpNum, ant_num, 'like', complex(1));
        for tn = 1:numTx
            for rn = 1:numRx
                data12(:, :, (tn - 1) * numRx + rn) = adcData{tn}(:, :, rn, f);
            end
        end

        rangeMap     = fft_1D(data12, ADCNum, ChirpNum, ant_num);
        rdmCube      = fft_2D(rangeMap, ADCNum, ChirpNum, ant_num);
        accumulateRD = incoherent_accumulation(rdmCube);

        % Background-subtracted RDM (cropped to 25 range bins)
        rdmDb     = abs(20 * log10(abs(accumulateRD) + eps) - backgroundMean_128);
        allRDM{f} = rdmDb(1:numRangeROI, :);

        % 2D CA-CFAR micro-Doppler profile for segmentation
        rxCfar                = CFAR_2D(accumulateRD);
        microDopplerRaw(f, :) = sum(rxCfar, 1);

        % Capon (MVDR) Range-Angle Map across first 25 range bins
        ramLinear = zeros(numRangeROI, num_vec);
        for rIdx = 1:numRangeROI
            snap = squeeze(rangeMap(rIdx, :, 1:numAntAoA)).';
            [spec, ~] = aoa_capon(snap, steering_vectors, true);
            ramLinear(rIdx, :) = spec;
        end
        ramDb     = 10 * log10(ramLinear + eps);
        allRAM{f} = ramDb;
        atmRaw(f, :) = sum(ramDb, 1);
    end

    microDoppler = microDopplerRaw';               % [128, totalFrames]
    atmSession   = 10 * log10(max(atmRaw', eps));  % [121, totalFrames]

    % 4. Automated micro-Doppler quiescent-interval segmentation
    [~, ~, centers] = detectMicroDopplerIntervals(microDoppler, 4, 3, 12, 10, applyAdjustment);

    % Save diagnostic micro-Doppler overview plot for visual quality inspection
    hFig = figure('Visible', 'off');
    imagesc(microDoppler); colormap(jet); hold on;
    for cVal = centers
        line([cVal, cVal], [0.5, size(microDoppler, 1) + 0.5], 'Color', 'w', 'LineStyle', '--', 'LineWidth', 1.2);
    end
    hold off; colorbar;
    xlabel('Frame Index (80 ms/frame)'); ylabel('Doppler Bin');
    title('2D CA-CFAR Micro-Doppler Sequence with Detected Boundaries');
    saveas(hFig, fullfile(outputDir, 'microDoppler_with_centers.png'));
    close(hFig);

    % 5. Duration-based invalid data removal (16..39 frames) & tensor alignment
    validCenters = unique(round(centers(centers >= 1 & centers <= totalFrames)));
    boundaries   = unique([1, validCenters, totalFrames]);

    targetFrames = 25;  % Uniform T = 25 frames (2.0 s)
    padLeft      = 3;   % Symmetric angle zero-padding: 121 -> 128 (+3 left, +4 right)
    padRight     = 4;

    segments = struct('start_frame', {}, 'end_frame', {}, 'raw_frames', {}, ...
                      'rat_aligned', {}, 'atm_aligned', {});
    segCount = 0;

    for k = 1 : length(boundaries) - 1
        sFrame = boundaries(k);
        eFrame = boundaries(k + 1);
        dur    = eFrame - sFrame;

        % Reject abnormal clips (<= 15 frames or >= 40 frames)
        if dur <= 15 || dur >= 40
            continue;
        end

        segCount  = segCount + 1;
        frameList = sFrame : eFrame;
        nSeg      = length(frameList);

        % Synchronous cross-modal slicing + spatial/temporal alignment
        ratAligned = zeros(targetFrames, numRangeROI, num_vec + padLeft + padRight, 'single');
        atmAligned = zeros(num_vec + padLeft + padRight, targetFrames, 'single');

        copyLen = min(nSeg, targetFrames); % Truncate >25 frames; tail zero-pad <25 frames
        for t = 1:copyLen
            ramSlice = single(allRAM{frameList(t)}); % [25, 121]
            ratAligned(t, :, (padLeft + 1) : (padLeft + num_vec)) = ramSlice;
            atmAligned((padLeft + 1) : (padLeft + num_vec), t)    = single(atmSession(:, frameList(t)));
        end

        segments(segCount).start_frame = sFrame;
        segments(segCount).end_frame   = eFrame;
        segments(segCount).raw_frames  = nSeg;
        segments(segCount).rat_aligned = ratAligned; % (Time=25, Range=25, Angle=128)
        segments(segCount).atm_aligned = atmAligned; % (Angle=128, Time=25)

        segDir = fullfile(outputDir, sprintf('G%02d', segCount));
        if ~exist(segDir, 'dir'), mkdir(segDir); end
        save(fullfile(segDir, 'aligned_sample.mat'), 'ratAligned', 'atmAligned', 'sFrame', 'eFrame');
    end

    fprintf('[preprocess_single_session] Retained %d valid segments (16..39 frames) out of %d intervals.\n', ...
            segCount, max(0, length(boundaries) - 1));
end
