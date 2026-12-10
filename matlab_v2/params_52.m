% Parameters for Task C (Section 5.2.2: Multi-UAV Formation + Improved APF)
V0 = 35; h0 = 400; g = 9.81;
tauv = 3; tauha = 0.4; tauhb = 2.5; tauwa = 1; tauwb = 1;
l = 100*sqrt(2); T = l/V0;
KX0 = [3.98 -1.57 -0.23 -0.79];
KX  = V0*KX0.*[1/l 1/(l*T) 1/V0 1/(V0*T)];
KY  = [0.01 -5 -400 100 -100];
KZ  = [-32.31 -6.51 33.07];

% Eq (2) flight envelope limits
phi_max   = deg2rad(30);
theta_max = deg2rad(15);
Vmin = 20; Vmax = 70; a_max = 5;
psi_rate_max = g * tan(phi_max) / V0;
h_rate_max   = V0 * tan(theta_max);

% Table 9 initial positions & V-formation rated offsets (Tables 1-2)
XL0 = [0 0];
P1  = [-100 0];
P2  = [100 0];
RD1 = [100;  100; 0];
RD2 = [100; -100; 0];

% Initial relative coordinates (Section 2C: x = XL - XW, y = YL - YW)
R0_1 = [XL0(1) - P1(1); XL0(2) - P1(2)];  % [ 100; 0]
R0_2 = [XL0(1) - P2(1); XL0(2) - P2(2)];  % [-100; 0]

% Bumpless Integrator2 ICs (Section 2D)
E1 = [-(KX(1)*R0_1(1)+KX(3)*V0)/KX(2); -(KY(1)*R0_1(2))/KY(2); 0; 0; 0];
E2 = [-(KX(1)*R0_2(1)+KX(3)*V0)/KX(2); -(KY(1)*R0_2(2))/KY(2); 0; 0; 0];

% Leader and shifted follower planned trajectories (Table 11, Fig 11)
p_traj_L  = [0; 0];
p_traj_F1 = [0; -100];   % yc = +100 -> Y_W = Y_L - 100
p_traj_F2 = [0;  100];   % yc = -100 -> Y_W = Y_L + 100
xi_traj_52 = 0.0;

if ~exist('case_id', 'var'), case_id = 1; end
if case_id == 1
    % Table 10: Case 1 (spacing > critical condition)
    OBS_52 = [
         600,  50, 100;
        1200, -50, 100;
        1800,  50, 100;
    ];
else
    % Case 2: obstacles closer (350 m spacing < critical switching boundary)
    OBS_52 = [
         600,  50, 100;
         950, -50, 100;
        1300,  50, 100;
    ];
end

% APF parameter vector passed into MATLAB Function blocks
% [g, phi_max, K_mpf, K_traj, K_alert, K_Fl, sigma_scale, ds_ratio, xi_max, R_obj, sigma_max]
sigma_scale_52 = 1.3;
sigma_max_52   = sigma_scale_52 * max(OBS_52(:, 3));
apf_vec = [ ...
    g, phi_max, 1.0, 2.0, 1.25, 0.8, ...
    sigma_scale_52, 0.5, pi/3, 100.0, sigma_max_52];

% Leader speed/altitude command (35 m/s, 400 m) over 220 s
tt_52 = (0:0.1:220)';
LCMD  = timeseries([V0*ones(size(tt_52)), zeros(size(tt_52)), h0*ones(size(tt_52))], tt_52);
