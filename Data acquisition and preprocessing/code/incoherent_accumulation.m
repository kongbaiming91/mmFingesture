function accumulateRD = incoherent_accumulation(RDM)
%INCOHERENT_ACCUMULATION Non-coherent integration across virtual channels.
%
%   Input:
%     RDM          - Complex Range-Doppler cube [n_samples, n_chirps, n_ant]
%
%   Output:
%     accumulateRD - Integrated Range-Doppler magnitude map [n_samples, n_chirps]

    accumulateRD = squeeze(sum(abs(RDM), 3)) / sqrt(size(RDM, 3));
end
