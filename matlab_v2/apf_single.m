% Run Task B (Section 5.2.1): Single UAV improved APF obstacle avoidance
% Compares Table 5 K_alert = 0.75 vs text requirement K_alert = 1.5 (> 1)
% Uses UAV motion guidance model eq (1)-(2) with autopilot time constants Table 3.
function summary = apf_single()
    addpath('E:\DKNM\v2');
    resDir = 'E:\DKNM\v2\results';
    if ~exist(resDir, 'dir'), mkdir(resDir); end

    run('E:\DKNM\v2\params_521.m');

    res_075 = simulate_single(0.75, p0_521, psi0_521, V0, h0, OBS_521, p_traj_521, xi_traj_521, cfg_521, tauwa, tauwb);
    res_150 = simulate_single(1.50, p0_521, psi0_521, V0, h0, OBS_521, p_traj_521, xi_traj_521, cfg_521, tauwa, tauwb);

    fprintf('=== 5.2.1 Single UAV APF Comparison ===\n');
    fprintf('K_alert=0.75: minDistToCenter=[%.2f, %.2f, %.2f] m, minClearance=[%.2f, %.2f, %.2f] m, finalTrackErr=%.2f m\n', ...
        res_075.minDist(1), res_075.minDist(2), res_075.minDist(3), ...
        res_075.minClear(1), res_075.minClear(2), res_075.minClear(3), res_075.endTrackErr);
    fprintf('K_alert=1.50: minDistToCenter=[%.2f, %.2f, %.2f] m, minClearance=[%.2f, %.2f, %.2f] m, finalTrackErr=%.2f m\n', ...
        res_150.minDist(1), res_150.minDist(2), res_150.minDist(3), ...
        res_150.minClear(1), res_150.minClear(2), res_150.minClear(3), res_150.endTrackErr);

    % Select K_alert = 1.50 if it gives safer obstacle clearance & matches text (> 1)
    best = res_150;
    if any(res_150.minClear <= 0) && all(res_075.minClear > 0)
        best = res_075;
    end

    % Fig 27: 3D UAV Flight Environment
    f27 = figure('Visible', 'off', 'Position', [100 100 800 620]);
    hold on; grid on;
    [hObs27, hSig27] = plot_obstacles_3d(OBS_521, h0, cfg_521.sigma_scale);
    hPath27  = plot3([0 2000], [0 2000], [h0 h0], 'k-', 'LineWidth', 1.8);
    hStart27 = plot3(0, 0, h0, 'g*', 'MarkerSize', 9, 'LineWidth', 1.5);
    hEnd27   = plot3(2000, 2000, h0, 'r*', 'MarkerSize', 9, 'LineWidth', 1.5);
    xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
    title('Fig 27 (5.2.1): UAV Flight Environment');
    xlim([0 2000]); ylim([0 2000]); zlim([0 1000]);
    view(38, 28);
    legend([hObs27, hSig27, hPath27, hStart27, hEnd27], ...
        {'Obstacles (R_{obs})', 'Avoidance boundary (\sigma)', 'Planned trajectory', 'Starting point', 'Ending point'}, ...
        'Location', 'best');
    saveas(f27, fullfile(resDir, 'Fig27.png'));
    close(f27);

    % Fig 28: Single UAV Obstacle Avoidance (3D + 2D + Mode comparison)
    f28 = figure('Visible', 'off', 'Position', [100 100 1120 520]);
    subplot(1,2,1); hold on; grid on;
    [hObs28, hSig28] = plot_obstacles_3d(OBS_521, h0, cfg_521.sigma_scale);
    hPath28 = plot3([0 2000], [0 2000], [h0 h0], 'k--', 'LineWidth', 1.4);
    hUav28  = plot3(best.X, best.Y, best.Z, 'b-', 'LineWidth', 2.0);
    xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
    title(sprintf('Fig 28 (5.2.1): 3D Avoidance (K_{alert}=%.2f)', best.K_alert));
    xlim([0 2000]); ylim([0 2000]); zlim([0 1000]);
    view(38, 28);
    legend([hObs28, hSig28, hPath28, hUav28], {'Obstacle', '\sigma boundary', 'Planned path', 'UAV trajectory'}, 'Location', 'best');

    subplot(1,2,2); hold on; grid on; axis equal;
    theta_c = linspace(0, 2*pi, 100);
    hObs2D = []; hSig2D = [];
    for k = 1:size(OBS_521, 1)
        ox = OBS_521(k,1); oy = OBS_521(k,2); R = OBS_521(k,3); sig = cfg_521.sigma_scale * R;
        h1 = fill(ox + R*cos(theta_c), oy + R*sin(theta_c), [1 0.85 0.3], 'EdgeColor', [0.85 0.5 0], 'LineWidth', 1.2);
        h2 = plot(ox + sig*cos(theta_c), oy + sig*sin(theta_c), ':', 'Color', [0.85 0.4 0], 'LineWidth', 1.0);
        if k == 1, hObs2D = h1; hSig2D = h2; end
    end
    hP2 = plot([0 2000], [0 2000], 'k--', 'LineWidth', 1.3);
    hA1 = plot(res_075.X, res_075.Y, 'm-.', 'LineWidth', 1.4);
    hA2 = plot(res_150.X, res_150.Y, 'b-', 'LineWidth', 2.0);
    xlabel('X (m)'); ylabel('Y (m)');
    title('Top View & K_{alert} Comparison');
    xlim([0 2000]); ylim([0 2000]);
    legend([hObs2D, hSig2D, hP2, hA1, hA2], {'Obs R', 'Obs \sigma', 'Planned path', 'K_{alert}=0.75', 'K_{alert}=1.50'}, 'Location', 'southeast');
    saveas(f28, fullfile(resDir, 'Fig28.png'));
    close(f28);

    % Save mode plot for 5.2.1
    f28m = figure('Visible', 'off', 'Position', [100 100 760 360]);
    stairs(res_150.t, res_150.mode, 'b-', 'LineWidth', 1.8); hold on;
    stairs(res_075.t, res_075.mode + 0.03, 'm--', 'LineWidth', 1.4);
    ylim([-0.1 1.25]); grid on;
    xlabel('t (s)'); ylabel('Avoidance Mode');
    title('5.2.1 Mode Switching vs Time');
    legend('K_{alert}=1.50', 'K_{alert}=0.75', 'Location', 'best');
    saveas(f28m, fullfile(resDir, 'Fig28_mode.png'));
    close(f28m);

    summary = struct('res_075', res_075, 'res_150', res_150, 'best', best);
    save(fullfile(resDir, 'summary_521.mat'), 'summary');
    disp('APF_SINGLE_OK');
end

function res = simulate_single(K_alert_val, p0, psi0, V0, h0, OBS, p_traj, xi_traj, cfg, tauwa, tauwb)
    cfg.K_alert = K_alert_val;
    dt = 0.05;
    T_end = 90.0;
    N = round(T_end / dt) + 1;
    t = (0:N-1)' * dt;

    X = zeros(N,1); Y = zeros(N,1); Z = h0 * ones(N,1);
    psi_arr = zeros(N,1); mode_arr = zeros(N,1);
    p = p0; psi = psi0; psi_dot = 0; V = V0;
    active = zeros(size(OBS, 1), 1);

    a2 = 1 / (tauwa * tauwb);
    a1 = 1 / tauwa + 1 / tauwb;
    psi_rate_max = cfg.g * tan(cfg.phi_max) / V0;
    psi_c_prev = psi;

    for i = 1:N
        X(i) = p(1); Y(i) = p(2); psi_arr(i) = psi;
        [psi_c_raw, mode, active] = APF_Guidance(p, psi, V, OBS, p_traj, xi_traj, active, cfg);
        mode_arr(i) = mode;

        % Apply eq (2) rate limit on course command
        dpsi_c = max(-psi_rate_max * dt, min(psi_rate_max * dt, psi_c_raw - psi_c_prev));
        psi_c = psi_c_prev + dpsi_c;
        psi_c_prev = psi_c;

        % Integrate autopilot (eq 1 & 4) + kinematics (eq 1)
        psi_ddot = -a1 * psi_dot - a2 * psi + a2 * psi_c;
        psi_dot  = psi_dot + psi_ddot * dt;
        psi      = psi + psi_dot * dt;
        p        = p + [V * cos(psi); V * sin(psi)] * dt;

        if p(1) >= 2000 && p(2) >= 2000
            X = X(1:i); Y = Y(1:i); Z = Z(1:i); t = t(1:i);
            psi_arr = psi_arr(1:i); mode_arr = mode_arr(1:i);
            break;
        end
    end

    nObs = size(OBS, 1);
    minDist = zeros(1, nObs);
    minClear = zeros(1, nObs);
    for k = 1:nObs
        d = hypot(X - OBS(k,1), Y - OBS(k,2));
        minDist(k)  = min(d);
        minClear(k) = minDist(k) - OBS(k,3);
    end
    traj_hat = [cos(xi_traj); sin(xi_traj)];
    end_rel = [X(end); Y(end)] - p_traj;
    endTrackErr = abs(-traj_hat(2)*end_rel(1) + traj_hat(1)*end_rel(2));

    res = struct('K_alert', K_alert_val, 't', t, 'X', X, 'Y', Y, 'Z', Z, ...
        'psi', psi_arr, 'mode', mode_arr, 'minDist', minDist, ...
        'minClear', minClear, 'endTrackErr', endTrackErr);
end

function [hObs, hSig] = plot_obstacles_3d(OBS, h0, sigma_scale)
    [sx, sy, sz] = sphere(24);
    hObs = []; hSig = [];
    for k = 1:size(OBS, 1)
        ox = OBS(k,1); oy = OBS(k,2); R = OBS(k,3); sig = sigma_scale * R;
        hs = surf(ox + R*sx, oy + R*sy, h0 + R*sz, 'FaceColor', [0.95 0.8 0.2], 'EdgeColor', 'none', 'FaceAlpha', 0.85);
        th = linspace(0, 2*pi, 80);
        hp = plot3(ox + sig*cos(th), oy + sig*sin(th), h0*ones(size(th)), 'r:', 'LineWidth', 1.1);
        if k == 1, hObs = hs; hSig = hp; end
    end
end
