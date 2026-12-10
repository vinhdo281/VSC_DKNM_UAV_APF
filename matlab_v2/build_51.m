% Programmatically build E:\DKNM\v2\Formation_51.slx from R2022b\Improved_APF.slx
function build_51()
    origPath = 'E:\DKNM\R2022b\Improved_APF.slx';
    outDir   = 'E:\DKNM\v2';
    mdlName  = 'Formation_51';
    dstPath  = fullfile(outDir, [mdlName '.slx']);

    if ~exist(outDir, 'dir'), mkdir(outDir); end

    if bdIsLoaded('Improved_APF'), close_system('Improved_APF', 0); end
    if bdIsLoaded(mdlName), close_system(mdlName, 0); end
    copyfile(origPath, dstPath, 'f');

    load_system('simulink');
    load_system('simulink_extras');
    load_system(dstPath);

    % Load base parameters so mask/block compilation works cleanly
    evalin('base', 'scen = 1; run(''E:\DKNM\v2\params_51.m'');');

    % 1. Upgrade 6 Transfer Fcn blocks + add eq (2) limits in Lead Mod and F1 Mod
    setup_autopilot_sub([mdlName '/Lead Mod']);
    setup_autopilot_sub([mdlName '/F1 Mod']);

    % 2. Replace Constant1 with From Workspace (LCMD)
    c1Pos = get_param([mdlName '/Constant1'], 'Position');
    c1H   = get_param([mdlName '/Constant1'], 'Handle');
    replace_block(mdlName, 'Handle', c1H, 'simulink/Sources/From Workspace', 'noprompt');
    newC1 = find_system(mdlName, 'SearchDepth', 1, 'BlockType', 'FromWorkspace');
    set_param(newC1{1}, ...
        'Name', 'LCMD_Source', ...
        'Position', c1Pos, ...
        'VariableName', 'LCMD', ...
        'OutputAfterFinalValue', 'Holding final value');

    % 3. Update Leader initial position & Goto5/Goto6 global visibility
    set_param([mdlName '/X,Y,h,V,Psi,Psi_dot_Calc/Integrator'],  'InitialCondition', 'XL0(1)');
    set_param([mdlName '/X,Y,h,V,Psi,Psi_dot_Calc/Integrator1'], 'InitialCondition', 'XL0(2)');
    set_param([mdlName '/Goto5'], 'TagVisibility', 'global');
    set_param([mdlName '/Goto6'], 'TagVisibility', 'global');

    % 4. Update Controller Gains & equilibrium constants
    set_param([mdlName '/Gain'],      'Gain', 'KX');
    set_param([mdlName '/Gain2'],     'Gain', 'KY');
    set_param([mdlName '/Gain1'],     'Gain', 'KZ');
    set_param([mdlName '/Constant3'], 'Value', '[V0; 0; h0]');
    set_param([mdlName '/Constant2'], 'Value', '[V0; 0; h0]');
    set_param([mdlName '/Manual Switch'], 'sw', '1');

    % 5. Parameterize Follower1 internal blocks before grouping into subsystem
    set_param([mdlName '/Rated Dist'],  'Value', 'RD');
    set_param([mdlName '/Integrator'],  'InitialCondition', 'RD(1)');
    set_param([mdlName '/Integrator1'], 'InitialCondition', 'RD(2)');
    set_param([mdlName '/Integrator2'], 'InitialCondition', 'E0');
    set_param([mdlName '/X,Y,h,V,Psi,Psi_dot_Calc1/Integrator'],  'InitialCondition', 'P0(1)');
    set_param([mdlName '/X,Y,h,V,Psi,Psi_dot_Calc1/Integrator1'], 'InitialCondition', 'P0(2)');

    % 6. Group all Follower blocks into Follower1 subsystem
    leaderNames = { ...
        'LCMD_Source', 'Demux1', 'Lead Mod', 'X,Y,h,V,Psi,Psi_dot_Calc', ...
        'Demux2', 'Mux2', 'To Workspace', 'Scope6', 'Goto5', 'Goto6'};
    topBlocks = find_system(mdlName, 'SearchDepth', 1, 'Type', 'block');
    fHandles = [];
    for i = 1:numel(topBlocks)
        bName = get_param(topBlocks{i}, 'Name');
        if ~ismember(bName, leaderNames)
            fHandles(end+1) = get_param(topBlocks{i}, 'Handle'); %#ok<AGROW>
        end
    end

    Simulink.BlockDiagram.createSubsystem(fHandles);
    newSubs = setdiff(find_system(mdlName, 'SearchDepth', 1, 'BlockType', 'SubSystem'), ...
        strcat(mdlName, '/', leaderNames));
    assert(numel(newSubs) == 1, 'Expected exactly 1 newly created follower subsystem');
    f1Path = [mdlName '/Follower1'];
    set_param(newSubs{1}, 'Name', 'Follower1');

    % Rename created Inports cleanly by checking which Demux2 port feeds them
    dm2Ph = get_param([mdlName '/Demux2'], 'PortHandles');
    f1Ph  = get_param(f1Path, 'PortHandles');
    portLabels = {'h_L', 'V_L', 'Psi_L'};
    for k = 1:numel(f1Ph.Inport)
        lineH = get_param(f1Ph.Inport(k), 'Line');
        srcP  = get_param(lineH, 'SrcPortHandle');
        idx   = find(dm2Ph.Outport == srcP);
        if ~isempty(idx) && idx >= 3 && idx <= 5
            inBlks = find_system(f1Path, 'SearchDepth', 1, 'BlockType', 'Inport', 'Port', num2str(k));
            if ~isempty(inBlks)
                set_param(inBlks{1}, 'Name', portLabels{idx - 2});
            end
        end
    end

    % Add Mask on Follower1 (RD, P0, E0)
    msk = Simulink.Mask.create(f1Path);
    msk.addParameter('Type', 'edit', 'Name', 'RD', 'Prompt', 'Rated distance [xc; yc; zc]');
    msk.addParameter('Type', 'edit', 'Name', 'P0', 'Prompt', 'Initial [X0 Y0]');
    msk.addParameter('Type', 'edit', 'Name', 'E0', 'Prompt', 'Bumpless Integrator2 IC');
    set_param(f1Path, 'RD', 'RD1', 'P0', 'P1', 'E0', 'E1');
    set_param([f1Path '/To Workspace1'], 'VariableName', 'F1_pos', 'SaveFormat', 'Array');

    % 7. Copy Follower1 -> Follower2 and wire Demux2 outports 3..5
    f1Pos = get_param(f1Path, 'Position');
    hOff  = (f1Pos(4) - f1Pos(2)) + 60;
    f2Path = [mdlName '/Follower2'];
    add_block(f1Path, f2Path, 'Position', [f1Pos(1), f1Pos(2)+hOff, f1Pos(3), f1Pos(4)+hOff]);
    set_param(f2Path, 'RD', 'RD2', 'P0', 'P2', 'E0', 'E2');
    set_param([f2Path '/To Workspace1'], 'VariableName', 'F2_pos', 'SaveFormat', 'Array');

    f2InBlks = find_system(f2Path, 'SearchDepth', 1, 'LookUnderMasks', 'all', 'BlockType', 'Inport');
    assert(numel(f2InBlks) == 3, 'Expected 3 masked Inports on Follower2');
    f2Ph = get_param(f2Path, 'PortHandles');
    for k = 1:numel(f2InBlks)
        inName = get_param(f2InBlks{k}, 'Name');
        pNum = str2double(get_param(f2InBlks{k}, 'Port'));
        if strcmp(inName, 'h_L'), srcOut = dm2Ph.Outport(3);
        elseif strcmp(inName, 'V_L'), srcOut = dm2Ph.Outport(4);
        elseif strcmp(inName, 'Psi_L'), srcOut = dm2Ph.Outport(5);
        else, srcOut = dm2Ph.Outport(pNum + 2);
        end
        add_line(mdlName, srcOut, f2Ph.Inport(pNum), 'autorouting', 'on');
    end

    % 8. Configure Signal Logging for Leader, Follower1, Follower2
    set_param(mdlName, ...
        'StopTime', '300', ...
        'SignalLogging', 'on', ...
        'SignalLoggingName', 'logsout', ...
        'InitFcn', 'run(''E:\DKNM\v2\params_51.m'');');

    log_port(dm2Ph.Outport(1), 'L_X');
    log_port(dm2Ph.Outport(2), 'L_Y');
    log_port(dm2Ph.Outport(3), 'L_h');
    log_port(dm2Ph.Outport(4), 'L_V');
    log_port(dm2Ph.Outport(5), 'L_psi');

    log_follower_signals(f1Path, 'F1');
    log_follower_signals(f2Path, 'F2');

    save_system(mdlName, dstPath);
    close_system(mdlName, 0);
    disp(['BUILD_51_OK: ' dstPath]);
end

function setup_autopilot_sub(subPath)
    % Replace 3 Transfer Fcn blocks with Transfer Fcn (with initial outputs)
    tfNames = {'Transfer Fcn', 'Transfer Fcn1', 'Transfer Fcn2'};
    inNames = {'Vc', 'Psi_c', 'hc'};
    tfParams = {
        {'1', '[tauv 1]', 'V0', 'V0'}, ...
        {'1', '[tauwa*tauwb tauwa+tauwb 1]', '0', '0'}, ...
        {'1', '[tauha*tauhb tauha+tauhb 1]', 'h0', 'h0'}
    };
    extraBlk = 'simulink_extras/Additional Linear/Transfer Fcn (with initial outputs)';

    for k = 1:3
        blkPath = [subPath '/' tfNames{k}];
        h = get_param(blkPath, 'Handle');
        pos = get_param(blkPath, 'Position');
        replace_block(subPath, 'Handle', h, extraBlk, 'noprompt');
        set_param(blkPath, ...
            'Position', pos, ...
            'N', tfParams{k}{1}, ...
            'D', tfParams{k}{2}, ...
            'Y0', tfParams{k}{3}, ...
            'U0', tfParams{k}{4});

        % Disconnect Inport -> Transfer Fcn and insert eq (2) limits
        inPath = [subPath '/' inNames{k}];
        inPh   = get_param(inPath, 'PortHandles');
        tfPh   = get_param(blkPath, 'PortHandles');
        ln     = get_param(tfPh.Inport(1), 'Line');
        if ln ~= -1, delete_line(ln); end

        inPos = get_param(inPath, 'Position');
        yMid  = round((pos(2) + pos(4)) / 2);

        if k == 1
            satPath  = [subPath '/Sat_V'];
            ratePath = [subPath '/Rate_V'];
            add_block('simulink/Discontinuities/Saturation', satPath, ...
                'Position', [inPos(3)+30, yMid-15, inPos(3)+65, yMid+15], ...
                'LowerLimit', 'Vmin', 'UpperLimit', 'Vmax');
            add_block('simulink/Discontinuities/Rate Limiter', ratePath, ...
                'Position', [inPos(3)+90, yMid-15, inPos(3)+125, yMid+15], ...
                'RisingSlewLimit', 'a_max', 'FallingSlewLimit', '-a_max', 'InitialCondition', 'V0');
            set_param(blkPath, 'Position', [inPos(3)+160, pos(2), inPos(3)+240, pos(4)]);
            satPh  = get_param(satPath, 'PortHandles');
            ratePh = get_param(ratePath, 'PortHandles');
            add_line(subPath, inPh.Outport(1), satPh.Inport(1), 'autorouting', 'on');
            add_line(subPath, satPh.Outport(1), ratePh.Inport(1), 'autorouting', 'on');
            add_line(subPath, ratePh.Outport(1), tfPh.Inport(1), 'autorouting', 'on');
        elseif k == 2
            ratePath = [subPath '/Rate_Psi'];
            add_block('simulink/Discontinuities/Rate Limiter', ratePath, ...
                'Position', [inPos(3)+60, yMid-15, inPos(3)+95, yMid+15], ...
                'RisingSlewLimit', 'psi_rate_max', 'FallingSlewLimit', '-psi_rate_max', 'InitialCondition', '0');
            set_param(blkPath, 'Position', [inPos(3)+160, pos(2), inPos(3)+240, pos(4)]);
            ratePh = get_param(ratePath, 'PortHandles');
            add_line(subPath, inPh.Outport(1), ratePh.Inport(1), 'autorouting', 'on');
            add_line(subPath, ratePh.Outport(1), tfPh.Inport(1), 'autorouting', 'on');
        else
            ratePath = [subPath '/Rate_h'];
            add_block('simulink/Discontinuities/Rate Limiter', ratePath, ...
                'Position', [inPos(3)+60, yMid-15, inPos(3)+95, yMid+15], ...
                'RisingSlewLimit', 'h_rate_max', 'FallingSlewLimit', '-h_rate_max', 'InitialCondition', 'h0');
            set_param(blkPath, 'Position', [inPos(3)+160, pos(2), inPos(3)+240, pos(4)]);
            ratePh = get_param(ratePath, 'PortHandles');
            add_line(subPath, inPh.Outport(1), ratePh.Inport(1), 'autorouting', 'on');
            add_line(subPath, ratePh.Outport(1), tfPh.Inport(1), 'autorouting', 'on');
        end
    end
end

function log_port(portH, sigName)
    set_param(portH, ...
        'DataLogging', 'on', ...
        'DataLoggingNameMode', 'Custom', ...
        'DataLoggingName', sigName);
end

function log_follower_signals(fPath, prefix)
    int1Ph = get_param([fPath '/Integrator'],  'PortHandles');
    int2Ph = get_param([fPath '/Integrator1'], 'PortHandles');
    sumPh  = get_param([fPath '/Sum'],         'PortHandles');
    dm3Ph  = get_param([fPath '/Demux3'],      'PortHandles');

    log_port(int1Ph.Outport(1), [prefix '_x']);
    log_port(int2Ph.Outport(1), [prefix '_y']);
    log_port(sumPh.Outport(1),  [prefix '_Z']);
    log_port(dm3Ph.Outport(1),  [prefix '_X']);
    log_port(dm3Ph.Outport(2),  [prefix '_Y']);
    log_port(dm3Ph.Outport(3),  [prefix '_h']);
    log_port(dm3Ph.Outport(4),  [prefix '_V']);
    log_port(dm3Ph.Outport(5),  [prefix '_psi']);
end
