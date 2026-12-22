function retVal = CFAR_2D(RDM)
%CFAR_2D 2D Cell-Averaging Constant False Alarm Rate (CA-CFAR) detector.
%
%   Applies a 2D sliding reference/guard window (Tr=8, Td=4, Gr=4, Gd=2,
%   P_fa=1e-6) on the non-coherently integrated Range-Doppler Map to suppress
%   residual noise before micro-Doppler quiescent-interval segmentation.

    % Reference and guard cell counts along range (r) and Doppler (d)
    Tr = 8;
    Td = 4;
    Gr = 4;
    Gd = 2;

    [r, c] = size(RDM);
    CFAR   = zeros(r, c);

    r_margin  = 2 * (Tr + Gr);
    d_margin  = 2 * (Td + Gd);
    gridSize  = (2 * Tr + 2 * Gr + 1) * (2 * Td + 2 * Gd + 1);
    numGcells = (2 * Gr + 1) * (2 * Gd + 1);
    numTcells = gridSize - numGcells;

    pfa        = 1e-6;
    alpha      = numTcells * (pfa^(-1 / numTcells) - 1);
    snr_offset = 10 * log10(alpha);

    RDM_db   = 10 * log10(abs(RDM) + eps);
    mean_val = mean(RDM_db, 'all');
    RDM_pad  = padarray(RDM_db, [Tr + Gr, Td + Gd], mean_val, 'both');

    for i = 1:r
        for j = 1:c
            sig_pow       = RDM_pad(i : i + r_margin, j : j + d_margin);
            guard_pow     = RDM_pad(i + Tr : i + Tr + 2 * Gr, j + Td : j + Td + 2 * Gd);
            noise_level   = (sum(sig_pow, 'all') - sum(guard_pow, 'all')) / numTcells;
            sig_threshold = noise_level + snr_offset;

            if RDM_pad(i + r_margin / 2, j + d_margin / 2) > sig_threshold
                CFAR(i, j) = RDM_db(i, j);
            end
        end
    end

    retVal = CFAR;
end
