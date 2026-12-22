function [spectrum, weights] = aoa_capon(x, steering_vector, magnitude)
%AOA_CAPON Forward-backward averaged Capon (MVDR) azimuth spectrum estimator.
%
%   Inputs:
%     x               - Snapshot matrix [num_ant, num_samples]
%     steering_vector - Steering matrix [num_theta, num_ant]
%     magnitude       - Boolean flag to return real magnitude spectrum (default: true)
%
%   Outputs:
%     spectrum        - Azimuth power spectrum [num_theta, 1]
%     weights         - Optimal Capon beamforming weights [num_ant, num_theta]

    [num_ant, num_samples] = size(x);
    [num_theta, sv_ant]    = size(steering_vector);

    if sv_ant ~= num_ant
        error('Steering vector mismatch: expected [num_theta, %d], got [num_theta, %d].', ...
              num_ant, sv_ant);
    end

    % 1. Sample covariance matrix with diagonal loading
    Rxx = (x * x') / num_samples + 1e-6 * eye(num_ant);

    % 2. Forward-backward spatial smoothing
    J    = fliplr(eye(num_ant));
    R_fb = 0.5 * (Rxx + J * conj(Rxx) * J);

    % 3. Covariance inversion and Capon spectrum evaluation
    R_inv       = inv(R_fb);
    first_term  = R_inv * steering_vector';
    denominator = zeros(num_theta, 1);
    for i = 1:num_theta
        sv             = steering_vector(i, :).';
        denominator(i) = real(sv' * R_inv * sv);
    end

    spectrum = 1 ./ denominator;
    weights  = first_term ./ denominator';

    if nargin < 3 || magnitude
        spectrum = abs(spectrum);
    end
end
