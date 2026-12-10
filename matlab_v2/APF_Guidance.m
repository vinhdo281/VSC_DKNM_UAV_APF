function [psi_c, mode, active_out, F_out] = APF_Guidance(p_i, psi, V, OBS, p_traj, xi_traj, active_prev, cfg)
% APF_GUIDANCE Improved Artificial Potential Field guidance (Eqs. 36-47).
% Inputs:
%   p_i         - 2x1 UAV position [X; Y] (m)
%   psi         - UAV heading angle (rad)
%   V           - UAV speed (m/s)
%   OBS         - Nx3 matrix [x_obs, y_obs, R_obs] (m)
%   p_traj      - 2x1 point on reference straight line [x0; y0] (m)
%   xi_traj     - reference path azimuth angle (rad)
%   active_prev - Nx1 binary latch flags from previous step
%   cfg         - parameter struct (g, phi_max, K_mpf, K_traj, K_alert, K_Fl,
%                 sigma_scale, ds_ratio, xi_max, R_obj, sigma_max)
% Outputs:
%   psi_c       - unwrapped course angle command (rad)
%   mode        - 1 if any obstacle avoidance is active, else 0
%   active_out  - updated Nx1 obstacle active flags
%   F_out       - 2x1 resultant virtual force vector

    V_eff    = max(V, 1e-3);
    v_vec    = [V_eff * cos(psi); V_eff * sin(psi)];
    v_hat    = v_vec / V_eff;
    traj_hat = [cos(xi_traj); sin(xi_traj)];

    % Eq (39) and Eq (38)
    R_min = (V_eff^2) / (cfg.g * tan(cfg.phi_max));
    d_s   = cfg.ds_ratio * R_min;
    S     = -v_hat * d_s;

    nObs = size(OBS, 1);
    active_out = zeros(nObs, 1);
    F_obs_sum  = [0; 0];

    for k = 1:nObs
        p_obs = OBS(k, 1:2)';
        R_obs = OBS(k, 3);
        sigma = cfg.sigma_scale * R_obs;

        d_obs = p_i - p_obs;
        d_iv  = dot(v_hat, d_obs);     % Eq (42)
        d_it  = dot(traj_hat, d_obs);  % Eq (43)

        was_active = (k <= numel(active_prev)) && (active_prev(k) > 0.5);
        enter_cond = (d_iv > -cfg.K_alert * (R_min + sigma)) && (d_iv < 0) && (d_it <= sigma);
        exit_cond  = (d_it > sigma);

        if was_active
            is_act = ~exit_cond;
        else
            is_act = enter_cond;
        end

        if is_act
            active_out(k) = 1;

            % Eq (36), (37), (40)
            d_c = p_obs - p_i + S;
            dc_norm = norm(d_c);
            if dc_norm < 1e-6
                cos_eta = 1.0;
                sin2_eta = 0.0;
            else
                cos_eta = max(-1.0, min(1.0, dot(d_c, v_hat) / dc_norm));
                sin2_eta = max(0.0, 1.0 - cos_eta^2);
            end

            if cos_eta > 0
                Gamma0 = (sigma / (sigma + R_min - d_s))^2;
            else
                Gamma0 = (sigma / (sigma + d_s))^2;
            end
            Gamma = (1 - Gamma0) * sin2_eta + Gamma0;
            J_mpf = cfg.K_mpf * exp(-Gamma * (dc_norm / sigma)^2);

            F_k = -J_mpf * (2 / (sigma^2)) * (d_c - (1 - Gamma0) * cos_eta * dc_norm * v_hat);
            F_obs_sum = F_obs_sum + F_k;
        end
    end

    % Eq (41): Trajectory vector field guidance
    e_err = p_i - p_traj;
    cross_term = e_err(1) * sin(xi_traj) - e_err(2) * cos(xi_traj);
    Delta_xi = (2 / pi) * cfg.xi_max * atan((cfg.K_traj / cfg.R_obj) * cross_term);
    F_traj = [cos(xi_traj + Delta_xi); sin(xi_traj + Delta_xi)];

    mode = double(any(active_out > 0.5));
    if mode > 0.5
        % Eq (44)
        F_out = F_obs_sum + (cfg.K_Fl / cfg.sigma_max) * F_traj;

        % Eq (47): Escape local extremum / exact head-on symmetry
        f_norm = norm(F_out);
        if f_norm < 1e-5 || dot(F_out, v_hat) < -0.999 * f_norm
            f_rep_mag = max(norm(F_obs_sum), 1e-3);
            a_esc = 0.8; b_esc = 1.2;
            alpha = psi;
            F_esc = [a_esc * f_rep_mag * cos(alpha); b_esc * f_rep_mag * sin(alpha)];
            if abs(sin(alpha)) < 1e-3
                % Add tiny lateral nudge along left normal when aligned with X axis
                F_esc = F_esc + 0.05 * f_rep_mag * [-sin(alpha); cos(alpha)];
            end
            F_out = F_esc + (cfg.K_Fl / cfg.sigma_max) * F_traj;
        end
    else
        F_out = F_traj;
    end

    % Eq (45)-(46) with continuous phase unwrapping relative to current psi
    if norm(F_out) < 1e-9
        raw_ang = xi_traj;
    else
        raw_ang = atan2(F_out(2), F_out(1));
    end
    diff_ang = atan2(sin(raw_ang - psi), cos(raw_ang - psi));
    psi_c = psi + diff_ang;
end
