% Master non-interactive runner for E:\DKNM\v2
% Usage: matlab.exe -batch "run('E:\DKNM\v2\run_all.m')"
addpath('E:\DKNM\v2');
cd('E:\DKNM\v2');

fprintf('=== [1/3] Building & Running 5.1 (Formation Keeping) ===\n');
build_51();
run_51();

fprintf('=== [2/3] Running 5.2.1 (Single UAV Improved APF) ===\n');
apf_single();

fprintf('=== [3/3] Building & Running 5.2.2 (Formation + APF Case 1/2) ===\n');
build_52();
run_52();

close all force;
bdclose('all');
fprintf('=== ALL_DONE ===\n');
