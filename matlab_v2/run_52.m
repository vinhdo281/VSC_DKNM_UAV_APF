% Run Task C (Section 5.2.2): Formation + APF Obstacle Avoidance (Case 1 & Case 2)
function run_52()
    resDir = 'E:\DKNM\v2\results';
    if ~exist(resDir, 'dir'), mkdir(resDir); end

    mdlPath = 'E:\DKNM\v2\Formation_APF_52.slx';
    if ~exist(mdlPath, 'file'), build_52(); end

    load_system(mdlPath);
    addpath('E:\DKNM\v2');

    csvRows = {};
    caseResults = cell(1, 2);

    for cid = 1:2
        assignin('base', 'case_id', cid);
        evalin('base', 'run(''E:\DKNM\v2\params_52.m'');');
        simOut = sim('Formation_APF_52', 'StopTime', '220');
        l = simOut.logsout;

        OBS  = evalin('base', 'OBS_52');
        RD1  = evalin('base', 'RD1');
        RD2  = evalin('base', 'RD2');
        h0   = evalin('base', 'h0');
        sigS = evalin('base', 'sigma_scale_52');

        L_X = l.get('L_X').Values; L_Y = l.get('L_Y').Values; L_h = l.get('L_h').Values;
        L_mode = l.get('L_mode').Values;

        F1_X = l.get('F1_X').Values; F1_Y = l.get('F1_Y').Values; F1_h = l.get('F1_h').Values;
        F1_x = l.get('F1_x').Values; F1_y = l.get('F1_y').Values; F1_mode = l.get('F1_mode').Values;

        F2_X = l.get('F2_X').Values; F2_Y = l.get('F2_Y').Values; F2_h = l.get('F2_h').Values;
        F2_x = l.get('F2_x').Values; F2_y = l.get('F2_y').Values; F2_mode = l.get('F2_mode').Values;

        % Common time grid for inter-UAV distance & recovery checks
        t_grid = (0:0.1:220)';
        LX = interp1(L_X.Time, L_X.Data, t_grid); LY = interp1(L_Y.Time, L_Y.Data, t_grid); LH = interp1(L_h.Time, L_h.Data, t_grid);
        F1X = interp1(F1_X.Time, F1_X.Data, t_grid); F1Y = interp1(F1_Y.Time, F1_Y.Data, t_grid); F1H = interp1(F1_h.Time, F1_h.Data, t_grid);
        F2X = interp1(F2_X.Time, F2_X.Data, t_grid); F2Y = interp1(F2_Y.Time, F2_Y.Data, t_grid); F2H = interp1(F2_h.Time, F2_h.Data, t_grid);

        F1xr = interp1(F1_x.Time, F1_x.Data, t_grid); F1yr = interp1(F1_y.Time, F1_y.Data, t_grid);
        F2xr = interp1(F2_x.Time, F2_x.Data, t_grid); F2yr = interp1(F2_y.Time, F2_y.Data, t_grid);

        Lm  = interp1(L_mode.Time,  L_mode.Data,  t_grid, 'previous');
        F1m = interp1(F1_mode.Time, F1_mode.Data, t_grid, 'previous');
        F2m = interp1(F2_mode.Time, F2_mode.Data, t_grid, 'previous');

        % Min distance to each obstacle
        minObs_L  = min_obs_dist(LX,  LY,  OBS);
        minObs_F1 = min_obs_dist(F1X, F1Y, OBS);
        minObs_F2 = min_obs_dist(F2X, F2Y, OBS);

        % Min inter-UAV distances
        d_LF1 = hypot(LX - F1X, LY - F1Y);
        d_LF2 = hypot(LX - F2X, LY - F2Y);
        d_F12 = hypot(F1X - F2X, F1Y - F2Y);

        [min_LF1, idx_LF1] = min(d_LF1);
        [min_LF2, idx_LF2] = min(d_LF2);
        [min_F12, idx_F12] = min(d_F12);

        % Formation recovery time after passing final obstacle (last X > OBS(end,1) + sigma)
        lastObsExitX = max(OBS(:,1)) + sigS * max(OBS(:,3));
        t_rec1 = calc_recovery_time(t_grid, F1X, F1xr, F1yr, RD1, lastObsExitX);
        t_rec2 = calc_recovery_time(t_grid, F2X, F2xr, F2yr, RD2, lastObsExitX);

        csvRows(end+1, :) = {sprintf('Case%d', cid), 'Leader', minObs_L(1), minObs_L(2), minObs_L(3), min_LF1, min_LF2, NaN, NaN, Lm(end)}; %#ok<AGROW>
        csvRows(end+1, :) = {sprintf('Case%d', cid), 'Follower1', minObs_F1(1), minObs_F1(2), minObs_F1(3), min_LF1, min_F12, t_rec1, abs(F1xr(end)-RD1(1))+abs(F1yr(end)-RD1(2)), F1m(end)}; %#ok<AGROW>
        csvRows(end+1, :) = {sprintf('Case%d', cid), 'Follower2', minObs_F2(1), minObs_F2(2), minObs_F2(3), min_LF2, min_F12, t_rec2, abs(F2xr(end)-RD2(1))+abs(F2yr(end)-RD2(2)), F2m(end)}; %#ok<AGROW>

        caseResults{cid} = struct( ...
            't', t_grid, 'OBS', OBS, 'h0', h0, 'sigS', sigS, ...
            'LX', LX, 'LY', LY, 'LH', LH, 'Lm', Lm, ...
            'F1X', F1X, 'F1Y', F1Y, 'F1H', F1H, 'F1m', F1m, ...
            'F2X', F2X, 'F2Y', F2Y, 'F2H', F2H, 'F2m', F2m, ...
            'd_LF1', d_LF1, 'd_LF2', d_LF2, 'd_F12', d_F12, ...
            'idx_LF1', idx_LF1, 'idx_LF2', idx_LF2, 'idx_F12', idx_F12);
    end

    c1 = caseResults{1};
    c2 = caseResults{2};

    % Fig 29: 3D Formation Flight Environment (Case 1)
    f29 = figure('Visible', 'off', 'Position', [100 100 820 620]);
    hold on; grid on;
    [hO29, hS29] = plot_obs_3d(c1.OBS, c1.h0, c1.sigS);
    hP29 = plot3([0 3000], [0 0], [c1.h0 c1.h0], 'k-', 'LineWidth', 1.8);
    hSt  = plot3([0 -100 100], [0 0 0], [c1.h0 c1.h0 c1.h0], 'g*', 'MarkerSize', 9, 'LineWidth', 1.4);
    hEn  = plot3(3000, 0, c1.h0, 'r*', 'MarkerSize', 9, 'LineWidth', 1.4);
    xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
    title('Fig 29 (5.2.2): 3D Flight Environment for Formation Flight');
    xlim([-200 3000]); ylim([-600 600]); zlim([0 900]); view(35, 28);
    legend([hO29, hS29, hP29, hSt, hEn], {'Obstacles', '\sigma boundary', 'Leader trajectory', 'Starting points', 'Ending point'}, 'Location', 'best');
    saveas(f29, fullfile(resDir, 'Fig29.png'));
    close(f29);

    % Fig 30: Obstacle Avoidance of 3 UAVs in Formation (Case 1)
    f30 = figure('Visible', 'off', 'Position', [100 100 920 620]);
    hold on; grid on;
    plot_obs_3d(c1.OBS, c1.h0, c1.sigS);
    hPlan = plot3([0 4500], [0 0], [c1.h0 c1.h0], 'k-', 'LineWidth', 1.5);
    hL    = plot3(c1.LX,  c1.LY,  c1.LH,  'b-', 'LineWidth', 1.9);
    hF1   = plot3(c1.F1X, c1.F1Y, c1.F1H, 'g-', 'LineWidth', 1.7);
    hF2   = plot3(c1.F2X, c1.F2Y, c1.F2H, 'r-', 'LineWidth', 1.7);
    % Mark closest inter-UAV positions (Pos 1, 2, 3)
    plot3(c1.LX(c1.idx_LF1), c1.LY(c1.idx_LF1), c1.LH(c1.idx_LF1), 'ko', 'MarkerFaceColor', 'y', 'MarkerSize', 7);
    plot3(c1.LX(c1.idx_LF2), c1.LY(c1.idx_LF2), c1.LH(c1.idx_LF2), 'ks', 'MarkerFaceColor', 'y', 'MarkerSize', 7);
    plot3(c1.F1X(c1.idx_F12), c1.F1Y(c1.idx_F12), c1.F1H(c1.idx_F12), 'kd', 'MarkerFaceColor', 'c', 'MarkerSize', 7);
    xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
    title('Fig 30 (5.2.2): Obstacle Avoidance of Three UAVs in Formation');
    xlim([-200 4200]); ylim([-400 400]); zlim([250 550]); view(35, 32);
    legend([hPlan, hL, hF1, hF2], {'Planned path', 'Leader UAV', 'Follower UAV 1', 'Follower UAV 2'}, 'Location', 'best');
    saveas(f30, fullfile(resDir, 'Fig30.png'));
    close(f30);

    % Fig 31: Detailed zoom around each of the 3 obstacles / closest positions
    f31 = figure('Visible', 'off', 'Position', [100 100 1240 420]);
    for k = 1:3
        subplot(1,3,k); hold on; grid on; axis equal;
        th = linspace(0, 2*pi, 100);
        ox = c1.OBS(k,1); oy = c1.OBS(k,2); R = c1.OBS(k,3);
        fill(ox + R*cos(th), oy + R*sin(th), [1 0.85 0.25], 'EdgeColor', [0.85 0.5 0]);
        plot(c1.LX, c1.LY, 'b-', c1.F1X, c1.F1Y, 'g-', c1.F2X, c1.F2Y, 'r-', 'LineWidth', 1.6);
        xlim([ox - 320, ox + 320]); ylim([-320, 320]);
        xlabel('X (m)'); ylabel('Y (m)');
        title(sprintf('(%c) Around Obstacle %d', 'a'+k-1, k));
        if k == 1, legend('Obstacle', 'Leader', 'Follower 1', 'Follower 2', 'Location', 'southeast'); end
    end
    saveas(f31, fullfile(resDir, 'Fig31.png'));
    close(f31);

    % Fig 32 (Case 1) & Fig 33 (Case 2): Flight Path + Mode Switch Comparison
    plot_case_fig(c1, 32, 'Case 1: Obstacle Spacing > Critical Boundary', fullfile(resDir, 'Fig32.png'));
    plot_case_fig(c2, 33, 'Case 2: Obstacle Spacing < Critical Boundary', fullfile(resDir, 'Fig33.png'));

    T_res = cell2table(csvRows, 'VariableNames', ...
        {'Case', 'UAV', 'MinObs1_m', 'MinObs2_m', 'MinObs3_m', 'MinPair1_m', 'MinPair2_m', 'RecoveryTime_s', 'EndRelErr_m', 'EndMode'});
    writetable(T_res, fullfile(resDir, 'results_52.csv'));
    disp(T_res);

    close_system('Formation_APF_52', 0);
    disp('RUN_52_OK');
end

function dmin = min_obs_dist(X, Y, OBS)
    dmin = zeros(1, size(OBS, 1));
    for k = 1:size(OBS, 1)
        dmin(k) = min(hypot(X - OBS(k,1), Y - OBS(k,2)));
    end
end

function t_rec = calc_recovery_time(t, X, xr, yr, RD, exitX)
    afterMask = X >= exitX;
    errOk = (abs(xr - RD(1)) < 5.0) & (abs(yr - RD(2)) < 5.0);
    idx0 = find(afterMask, 1, 'first');
    t_rec = NaN;
    if isempty(idx0), return; end
    for i = idx0:numel(t)
        if all(errOk(i:end))
            t_rec = t(i);
            return;
        end
    end
end

function [hObs, hSig] = plot_obs_3d(OBS, h0, sigS)
    [sx, sy, sz] = sphere(24);
    hObs = []; hSig = [];
    for k = 1:size(OBS, 1)
        ox = OBS(k,1); oy = OBS(k,2); R = OBS(k,3); sig = sigS * R;
        hs = surf(ox + R*sx, oy + R*sy, h0 + R*sz, 'FaceColor', [0.95 0.8 0.2], 'EdgeColor', 'none', 'FaceAlpha', 0.85);
        th = linspace(0, 2*pi, 80);
        hp = plot3(ox + sig*cos(th), oy + sig*sin(th), h0*ones(size(th)), 'r:', 'LineWidth', 1.1);
        if k == 1, hObs = hs; hSig = hp; end
    end
end

function plot_case_fig(c, figNum, subTitle, outPath)
    f = figure('Visible', 'off', 'Position', [100 100 1180 480]);
    subplot(1,2,1); hold on; grid on;
    th = linspace(0, 2*pi, 100);
    for k = 1:size(c.OBS, 1)
        ox = c.OBS(k,1); oy = c.OBS(k,2); R = c.OBS(k,3);
        fill(ox + R*cos(th), oy + R*sin(th), [1 0.85 0.25], 'EdgeColor', [0.85 0.5 0]);
        plot(ox + c.sigS*R*cos(th), oy + c.sigS*R*sin(th), ':', 'Color', [0.85 0.4 0]);
    end
    hPlan = plot([0 4500], [0 0], 'k--', 'LineWidth', 1.3);
    hL  = plot(c.LX,  c.LY,  'b-', 'LineWidth', 1.8);
    hF1 = plot(c.F1X, c.F1Y, 'g-', 'LineWidth', 1.5);
    hF2 = plot(c.F2X, c.F2Y, 'r-', 'LineWidth', 1.5);
    xlabel('X (m)'); ylabel('Y (m)');
    xlim([-200 4200]); ylim([-350 350]);
    title(sprintf('Fig %d(a): %s', figNum, subTitle));
    legend([hPlan, hL, hF1, hF2], {'Planned path', 'Leader', 'Follower 1', 'Follower 2'}, 'Location', 'best');

    subplot(1,2,2); hold on; grid on;
    stairs(c.t, c.Lm,  'b-',  'LineWidth', 1.8);
    stairs(c.t, c.F1m + 0.02, 'g--', 'LineWidth', 1.4);
    stairs(c.t, c.F2m - 0.02, 'r-.', 'LineWidth', 1.4);
    xlim([0 100]); ylim([-0.15 1.2]);
    xlabel('t (s)'); ylabel('Mode (0=Formation, 1=Avoidance)');
    title(sprintf('Fig %d(b): Mode Switching', figNum));
    legend('Leader UAV', 'Follower UAV 1', 'Follower UAV 2', 'Location', 'best');
    saveas(f, outPath);
    close(f);
end
