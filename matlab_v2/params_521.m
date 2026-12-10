% Parameters for Task B (Section 5.2.1: Single UAV Obstacle Avoidance)
V0 = 35; h0 = 400; g = 9.81;
tauv = 3; tauha = 0.4; tauhb = 2.5; tauwa = 1; tauwb = 1;

% UAV initial state (Table 6)
p0_521   = [0; 0];
psi0_521 = deg2rad(45);

% Obstacles (Table 7): [x, y, R_obs] (all at z = 400 m)
OBS_521 = [
    500,  450, 150;
    800, 1000, 150;
   1400, 1200, 100;
];

% Planned straight trajectory (Table 8): (0,0,400) -> (2000,2000,400)
p_traj_521  = [0; 0];
xi_traj_521 = atan2(2000, 2000);

% APF parameters (Table 5 + chosen unstated parameters documented in GIA_DINH.md)
cfg_521 = struct();
cfg_521.g           = g;
cfg_521.phi_max     = deg2rad(30);
cfg_521.K_mpf       = 1.0;
cfg_521.K_traj      = 2.0;
cfg_521.K_alert     = 1.5;      % > 1 per text after eq (43); script compares 0.75 vs 1.5
cfg_521.K_Fl        = 0.8;
cfg_521.sigma_scale = 1.3;
cfg_521.ds_ratio    = 0.5;
cfg_521.xi_max      = pi / 3;
cfg_521.R_obj       = 100;
cfg_521.sigma_max   = cfg_521.sigma_scale * max(OBS_521(:, 3));
