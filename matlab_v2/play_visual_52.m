% Live animated visual replay of the currently simulated Formation_APF_52 model
function play_visual_52()
    if evalin('base', 'exist(''out'', ''var'') && isa(out, ''Simulink.SimulationOutput'')')
        l = evalin('base', 'out.logsout');
    elseif evalin('base', 'exist(''logsout'', ''var'')')
        l = evalin('base', 'logsout');
    else
        evalin('base', 'case_id = 1; run(''E:\DKNM\v2\params_52.m'');');
        simOut = sim('Formation_APF_52', 'StopTime', '220');
        l = simOut.logsout;
    end

    if evalin('base', 'exist(''OBS_52'', ''var'')')
        OBS = evalin('base', 'OBS_52');
    else
        OBS = [600 50 100; 1200 -50 100; 1800 50 100];
    end
    sigS = 1.3;
    h0   = 400;

    t_grid = (0:0.5:125)';
    LX  = interp1(l.get('L_X').Values.Time,   l.get('L_X').Values.Data,   t_grid);
    LY  = interp1(l.get('L_Y').Values.Time,   l.get('L_Y').Values.Data,   t_grid);
    LH  = interp1(l.get('L_h').Values.Time,   l.get('L_h').Values.Data,   t_grid);
    Lp  = interp1(l.get('L_psi').Values.Time, l.get('L_psi').Values.Data, t_grid);
    Lm  = interp1(l.get('L_mode').Values.Time, l.get('L_mode').Values.Data, t_grid, 'previous');

    F1X = interp1(l.get('F1_X').Values.Time,   l.get('F1_X').Values.Data,   t_grid);
    F1Y = interp1(l.get('F1_Y').Values.Time,   l.get('F1_Y').Values.Data,   t_grid);
    F1H = interp1(l.get('F1_h').Values.Time,   l.get('F1_h').Values.Data,   t_grid);
    F1p = interp1(l.get('F1_psi').Values.Time, l.get('F1_psi').Values.Data, t_grid);
    F1m = interp1(l.get('F1_mode').Values.Time, l.get('F1_mode').Values.Data, t_grid, 'previous');
    F1xr = interp1(l.get('F1_x').Values.Time, l.get('F1_x').Values.Data, t_grid);
    F1yr = interp1(l.get('F1_y').Values.Time, l.get('F1_y').Values.Data, t_grid);

    F2X = interp1(l.get('F2_X').Values.Time,   l.get('F2_X').Values.Data,   t_grid);
    F2Y = interp1(l.get('F2_Y').Values.Time,   l.get('F2_Y').Values.Data,   t_grid);
    F2H = interp1(l.get('F2_h').Values.Time,   l.get('F2_h').Values.Data,   t_grid);
    F2p = interp1(l.get('F2_psi').Values.Time, l.get('F2_psi').Values.Data, t_grid);
    F2m = interp1(l.get('F2_mode').Values.Time, l.get('F2_mode').Values.Data, t_grid, 'previous');
    F2xr = interp1(l.get('F2_x').Values.Time, l.get('F2_x').Values.Data, t_grid);
    F2yr = interp1(l.get('F2_y').Values.Time, l.get('F2_y').Values.Data, t_grid);

    fig = figure('Name', 'Mo phong truc quan: Doi hinh 3 UAV + APF Cai tien', ...
        'NumberTitle', 'off', 'Color', 'w', 'Position', [180, 120, 1800, 920]);

    % Left: 2D Top-down Tactical Animation
    ax2 = subplot(2,2,[1 3]); hold(ax2, 'on'); grid(ax2, 'on');
    th = linspace(0, 2*pi, 90);
    for k = 1:size(OBS, 1)
        ox = OBS(k,1); oy = OBS(k,2); R = OBS(k,3);
        fill(ax2, ox + R*cos(th), oy + R*sin(th), [1 0.85 0.25], 'EdgeColor', [0.85 0.5 0], 'LineWidth', 1.4);
        plot(ax2, ox + sigS*R*cos(th), oy + sigS*R*sin(th), ':', 'Color', [0.9 0.45 0], 'LineWidth', 1.1);
    end
    plot(ax2, [-200 4400], [0 0], 'k--', 'LineWidth', 1.1);
    plot(ax2, [-200 4400], [-100 -100], ':', 'Color', [0.5 0.8 0.5], 'LineWidth', 0.9);
    plot(ax2, [-200 4400], [100 100],   ':', 'Color', [0.9 0.6 0.6], 'LineWidth', 0.9);

    trL  = plot(ax2, LX(1),  LY(1),  'b-', 'LineWidth', 2.0);
    trF1 = plot(ax2, F1X(1), F1Y(1), 'g-', 'LineWidth', 1.7);
    trF2 = plot(ax2, F2X(1), F2Y(1), 'r-', 'LineWidth', 1.7);
    vLink = plot(ax2, [F1X(1) LX(1) F2X(1)], [F1Y(1) LY(1) F2Y(1)], 'k:', 'LineWidth', 1.3);

    uavL  = patch(ax2, NaN, NaN, 'b', 'EdgeColor', 'k');
    uavF1 = patch(ax2, NaN, NaN, 'g', 'EdgeColor', 'k');
    uavF2 = patch(ax2, NaN, NaN, 'r', 'EdgeColor', 'k');

    xlim(ax2, [-200 4300]); ylim(ax2, [-350 350]);
    xlabel(ax2, 'X (m)'); ylabel(ax2, 'Y (m)');
    htTitle = title(ax2, 'Initializing...', 'FontSize', 12, 'FontWeight', 'bold');
    legend(ax2, [trL, trF1, trF2], {'Leader UAV', 'Follower 1', 'Follower 2'}, 'Location', 'northeast');

    % Top-right: 3D View
    ax3 = subplot(2,2,2); hold(ax3, 'on'); grid(ax3, 'on');
    [sx, sy, sz] = sphere(20);
    for k = 1:size(OBS, 1)
        ox = OBS(k,1); oy = OBS(k,2); R = OBS(k,3);
        surf(ax3, ox + R*sx, oy + R*sy, h0 + R*sz, 'FaceColor', [0.95 0.8 0.2], 'EdgeColor', 'none', 'FaceAlpha', 0.8);
    end
    plot3(ax3, [-200 4300], [0 0], [h0 h0], 'k--', 'LineWidth', 1.1);
    tr3L  = plot3(ax3, LX(1),  LY(1),  LH(1),  'b-', 'LineWidth', 1.8);
    tr3F1 = plot3(ax3, F1X(1), F1Y(1), F1H(1), 'g-', 'LineWidth', 1.5);
    tr3F2 = plot3(ax3, F2X(1), F2Y(1), F2H(1), 'r-', 'LineWidth', 1.5);
    mk3L  = plot3(ax3, LX(1),  LY(1),  LH(1),  'bo', 'MarkerFaceColor', 'b', 'MarkerSize', 7);
    mk3F1 = plot3(ax3, F1X(1), F1Y(1), F1H(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 7);
    mk3F2 = plot3(ax3, F2X(1), F2Y(1), F2H(1), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 7);
    xlim(ax3, [-200 4300]); ylim(ax3, [-350 350]); zlim(ax3, [250 550]);
    view(ax3, 32, 28);
    xlabel(ax3, 'x (m)'); ylabel(ax3, 'y (m)'); zlabel(ax3, 'z (m)');
    title(ax3, '3D Formation & Obstacle Avoidance');

    % Bottom-right: Mode Switching & Formation Error
    ax4 = subplot(2,2,4); hold(ax4, 'on'); grid(ax4, 'on');
    yyaxis(ax4, 'left');
    hModL  = stairs(ax4, t_grid(1), Lm(1),  'b-', 'LineWidth', 1.8);
    hModF1 = stairs(ax4, t_grid(1), F1m(1), 'g--', 'LineWidth', 1.3);
    hModF2 = stairs(ax4, t_grid(1), F2m(1), 'r-.', 'LineWidth', 1.3);
    ylim(ax4, [-0.1 1.25]); ylabel(ax4, 'APF Mode (0=Formation, 1=Avoid)');

    yyaxis(ax4, 'right');
    err1 = hypot(F1xr - 100, F1yr - 100);
    err2 = hypot(F2xr - 100, F2yr + 100);
    hErr1 = plot(ax4, t_grid(1), err1(1), 'c-', 'LineWidth', 1.3);
    hErr2 = plot(ax4, t_grid(1), err2(1), 'm-', 'LineWidth', 1.3);
    ylabel(ax4, 'Formation Error (m)');
    xlim(ax4, [0 t_grid(end)]); xlabel(ax4, 't (s)');
    title(ax4, 'Mode Switching & Formation Convergence');

    for i = 1:numel(t_grid)
        if ~ishandle(fig), break; end
        set(trL,  'XData', LX(1:i),  'YData', LY(1:i));
        set(trF1, 'XData', F1X(1:i), 'YData', F1Y(1:i));
        set(trF2, 'XData', F2X(1:i), 'YData', F2Y(1:i));
        set(vLink, 'XData', [F1X(i) LX(i) F2X(i)], 'YData', [F1Y(i) LY(i) F2Y(i)]);

        [pxL, pyL]   = uav_tri(LX(i),  LY(i),  Lp(i),  65, 22);
        [pxF1, pyF1] = uav_tri(F1X(i), F1Y(i), F1p(i), 60, 20);
        [pxF2, pyF2] = uav_tri(F2X(i), F2Y(i), F2p(i), 60, 20);
        set(uavL,  'XData', pxL,  'YData', pyL);
        set(uavF1, 'XData', pxF1, 'YData', pyF1);
        set(uavF2, 'XData', pxF2, 'YData', pyF2);

        set(tr3L,  'XData', LX(1:i),  'YData', LY(1:i),  'ZData', LH(1:i));
        set(tr3F1, 'XData', F1X(1:i), 'YData', F1Y(1:i), 'ZData', F1H(1:i));
        set(tr3F2, 'XData', F2X(1:i), 'YData', F2Y(1:i), 'ZData', F2H(1:i));
        set(mk3L,  'XData', LX(i),  'YData', LY(i),  'ZData', LH(i));
        set(mk3F1, 'XData', F1X(i), 'YData', F1Y(i), 'ZData', F1H(i));
        set(mk3F2, 'XData', F2X(i), 'YData', F2Y(i), 'ZData', F2H(i));

        set(hModL,  'XData', t_grid(1:i), 'YData', Lm(1:i));
        set(hModF1, 'XData', t_grid(1:i), 'YData', F1m(1:i));
        set(hModF2, 'XData', t_grid(1:i), 'YData', F2m(1:i));
        set(hErr1,  'XData', t_grid(1:i), 'YData', err1(1:i));
        set(hErr2,  'XData', t_grid(1:i), 'YData', err2(1:i));

        dPair = min([hypot(LX(i)-F1X(i), LY(i)-F1Y(i)), hypot(LX(i)-F2X(i), LY(i)-F2Y(i)), hypot(F1X(i)-F2X(i), F1Y(i)-F2Y(i))]);
        set(htTitle, 'String', sprintf('t = %.1f s | Mode [L=%d, F1=%d, F2=%d] | MinPair = %.1f m | F1 Err = %.1f m, F2 Err = %.1f m', ...
            t_grid(i), round(Lm(i)), round(F1m(i)), round(F2m(i)), dPair, err1(i), err2(i)));

        drawnow limitrate;
        pause(0.025);
    end
end

function [px, py] = uav_tri(cx, cy, psi, len, half_w)
    pts = [len, 0; -len*0.55, half_w; -len*0.35, 0; -len*0.55, -half_w]';
    R = [cos(psi), -sin(psi); sin(psi), cos(psi)];
    rot = R * pts;
    px = cx + rot(1, :);
    py = cy + rot(2, :);
end
