% Run Task A (scenarios 5.1.1 - 5.1.4), generate Figs 16-26 and results_51.csv
function run_51()
    resDir = 'E:\DKNM\v2\results';
    if ~exist(resDir, 'dir'), mkdir(resDir); end

    mdlPath = 'E:\DKNM\v2\Formation_51.slx';
    if ~exist(mdlPath, 'file'), build_51(); end

    load_system(mdlPath);
    addpath('E:\DKNM\v2');

    scenNames = {'5.1.1_speed', '5.1.2_alt', '5.1.3_heading', '5.1.4_combined'};
    csvRows = {};

    for s = 1:4
        assignin('base', 'scen', s);
        evalin('base', 'run(''E:\DKNM\v2\params_51.m'');');
        simOut = sim('Formation_51', 'StopTime', '300');
        logs = simOut.logsout;

        L_X = logs.get('L_X').Values; L_Y = logs.get('L_Y').Values;
        L_h = logs.get('L_h').Values; L_V = logs.get('L_V').Values; L_psi = logs.get('L_psi').Values;

        F1_x = logs.get('F1_x').Values; F1_y = logs.get('F1_y').Values; F1_Z = logs.get('F1_Z').Values;
        F1_X = logs.get('F1_X').Values; F1_Y = logs.get('F1_Y').Values;
        F1_h = logs.get('F1_h').Values; F1_V = logs.get('F1_V').Values; F1_psi = logs.get('F1_psi').Values;

        F2_x = logs.get('F2_x').Values; F2_y = logs.get('F2_y').Values; F2_Z = logs.get('F2_Z').Values;
        F2_X = logs.get('F2_X').Values; F2_Y = logs.get('F2_Y').Values;
        F2_h = logs.get('F2_h').Values; F2_V = logs.get('F2_V').Values; F2_psi = logs.get('F2_psi').Values;

        LCMD_ts = evalin('base', 'LCMD');
        RD1 = evalin('base', 'RD1');
        RD2 = evalin('base', 'RD2');

        % Metrics for results_51.csv
        dx1 = max(abs(F1_x.Data - RD1(1))); dy1 = max(abs(F1_y.Data - RD1(2))); dz1 = max(abs(F1_Z.Data - RD1(3)));
        dx2 = max(abs(F2_x.Data - RD2(1))); dy2 = max(abs(F2_y.Data - RD2(2))); dz2 = max(abs(F2_Z.Data - RD2(3)));
        csvRows(end+1, :) = {scenNames{s}, 'Follower1', dx1, dy1, dz1, ...
            abs(F1_x.Data(end)-RD1(1)), abs(F1_y.Data(end)-RD1(2)), abs(F1_Z.Data(end)), ...
            rad2deg(L_psi.Data(end)), rad2deg(F1_psi.Data(end))}; %#ok<AGROW>
        csvRows(end+1, :) = {scenNames{s}, 'Follower2', dx2, dy2, dz2, ...
            abs(F2_x.Data(end)-RD2(1)), abs(F2_y.Data(end)-RD2(2)), abs(F2_Z.Data(end)), ...
            rad2deg(L_psi.Data(end)), rad2deg(F2_psi.Data(end))}; %#ok<AGROW>

        % Plot States (Figs 16, 18, 21, 23) and Distances (Figs 17, 19, 22, 24)
        tLim = 200;
        figStateMap = [16, 18, 21, 23];
        figDistMap  = [17, 19, 22, 24];

        f1 = figure('Visible', 'off', 'Position', [100 100 820 680]);
        subplot(3,1,1);
        plot(LCMD_ts.Time, LCMD_ts.Data(:,3), 'm:', L_h.Time, L_h.Data, 'b-', F1_h.Time, F1_h.Data, 'g--', F2_h.Time, F2_h.Data, 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('h (m)'); title(sprintf('Fig %d (%s): Altitude, Speed, Yaw', figStateMap(s), strrep(scenNames{s},'_',' ')));
        legend('Input','Leader','Follower 1','Follower 2','Location','best');

        subplot(3,1,2);
        plot(LCMD_ts.Time, LCMD_ts.Data(:,1), 'm:', L_V.Time, L_V.Data, 'b-', F1_V.Time, F1_V.Data, 'g--', F2_V.Time, F2_V.Data, 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('V (m/s)');

        subplot(3,1,3);
        plot(LCMD_ts.Time, rad2deg(LCMD_ts.Data(:,2)), 'm:', L_psi.Time, rad2deg(L_psi.Data), 'b-', F1_psi.Time, rad2deg(F1_psi.Data), 'g--', F2_psi.Time, rad2deg(F2_psi.Data), 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('Yaw angle (deg)'); xlabel('t (s)');
        saveas(f1, fullfile(resDir, sprintf('Fig%d.png', figStateMap(s))));
        close(f1);

        f2 = figure('Visible', 'off', 'Position', [100 100 820 680]);
        subplot(3,1,1);
        plot(F1_y.Time, F1_y.Data, 'b-', F2_y.Time, F2_y.Data, 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('y (m)'); title(sprintf('Fig %d (%s): Relative Distances y, z, x', figDistMap(s), strrep(scenNames{s},'_',' ')));
        legend('Follower 1','Follower 2','Location','best');

        subplot(3,1,2);
        plot(F1_Z.Time, F1_Z.Data, 'b-', F2_Z.Time, F2_Z.Data, 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('z (m)');

        subplot(3,1,3);
        plot(F1_x.Time, F1_x.Data, 'b-', F2_x.Time, F2_x.Data, 'r--', 'LineWidth', 1.2);
        xlim([0 tLim]); grid on; ylabel('x (m)'); xlabel('t (s)');
        saveas(f2, fullfile(resDir, sprintf('Fig%d.png', figDistMap(s))));
        close(f2);

        % Extra trajectory figures for 5.1.3 (Fig 20) and 5.1.4 (Fig 25, Fig 26)
        if s == 3
            f20 = figure('Visible', 'off', 'Position', [100 100 760 580]);
            plot(L_X.Data, L_Y.Data, 'b-', F1_X.Data, F1_Y.Data, 'g--', F2_X.Data, F2_Y.Data, 'r-.', 'LineWidth', 1.3);
            axis equal; grid on; xlabel('X (m)'); ylabel('Y (m)');
            title('Fig 20 (5.1.3): Formation Trajectory (+60 deg turn)');
            legend('Leader','Follower 1','Follower 2','Location','best');
            saveas(f20, fullfile(resDir, 'Fig20.png'));
            close(f20);
        elseif s == 4
            f25 = figure('Visible', 'off', 'Position', [100 100 780 600]);
            plot3(L_X.Data, L_Y.Data, L_h.Data, 'b-', F1_X.Data, F1_Y.Data, F1_h.Data, 'g--', F2_X.Data, F2_Y.Data, F2_h.Data, 'r-.', 'LineWidth', 1.3);
            grid on; xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
            title('Fig 25 (5.1.4): 3D View of UAV Formation Keeping');
            legend('Leader','Follower 1','Follower 2','Location','best');
            view(35, 30);
            saveas(f25, fullfile(resDir, 'Fig25.png'));
            close(f25);

            f26 = figure('Visible', 'off', 'Position', [100 100 760 580]);
            plot(L_X.Data, L_Y.Data, 'b-', F1_X.Data, F1_Y.Data, 'g--', F2_X.Data, F2_Y.Data, 'r-.', 'LineWidth', 1.3);
            axis equal; grid on; xlabel('x (m)'); ylabel('y (m)');
            title('Fig 26 (5.1.4): Top View of UAV Formation Keeping');
            legend('Leader','Follower 1','Follower 2','Location','best');
            saveas(f26, fullfile(resDir, 'Fig26.png'));
            close(f26);
        end
    end

    T_res = cell2table(csvRows, 'VariableNames', ...
        {'Scenario', 'UAV', 'MaxErr_x_m', 'MaxErr_y_m', 'MaxErr_z_m', 'EndErr_x_m', 'EndErr_y_m', 'EndErr_z_m', 'EndPsi_L_deg', 'EndPsi_F_deg'});
    writetable(T_res, fullfile(resDir, 'results_51.csv'));
    disp(T_res);
    close_system('Formation_51', 0);
    disp('RUN_51_OK');
end
