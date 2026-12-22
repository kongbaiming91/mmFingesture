function [num_vec, steering_vectors] = gen_steering_vec(ang_est_range, ang_est_resolution, num_ant)
%GEN_STEERING_VEC Generate ULA steering vector matrix (half-wavelength spacing).
%
%   Inputs:
%     ang_est_range      - Azimuth half-range in degrees (e.g., 60 for -60 to +60 deg)
%     ang_est_resolution - Angular step size in degrees (e.g., 1 deg)
%     num_ant            - Number of virtual ULA elements (8 for azimuth AoA)
%
%   Outputs:
%     num_vec            - Number of discrete azimuth bins (121 for -60:1:+60 deg)
%     steering_vectors   - Complex steering matrix [num_vec, num_ant]

    num_vec          = round(2 * ang_est_range / ang_est_resolution + 1);
    steering_vectors = zeros(num_vec, num_ant, 'like', complex(1));

    for kk = 1:num_vec
        theta_deg = -ang_est_range + (kk - 1) * ang_est_resolution;
        theta_rad = deg2rad(theta_deg);
        for jj = 1:num_ant
            phase = -pi * (jj - 1) * sin(theta_rad);
            steering_vectors(kk, jj) = cos(phase) + 1i * sin(phase);
        end
    end
end
