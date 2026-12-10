% Parameters and leader maneuver scenarios for Task A (Section 5.1)
V0 = 35; h0 = 200; g = 9.81;
tauv = 3; tauha = 0.4; tauhb = 2.5; tauwa = 1; tauwb = 1;
l = 100*sqrt(2); T = l/V0;
KX0 = [3.98 -1.57 -0.23 -0.79];
KX  = V0*KX0.*[1/l 1/(l*T) 1/V0 1/(V0*T)];
KY  = [0.01 -5 -400 100 -100];
KZ  = [-32.31 -6.51 33.07];

% Eq (2) maneuver & flight envelope limits (documented in GIA_DINH.md)
phi_max   = deg2rad(30);
theta_max = deg2rad(15);
Vmin = 20; Vmax = 70; a_max = 5;
psi_rate_max = g * tan(phi_max) / V0;
h_rate_max   = V0 * tan(theta_max);

XL0 = [0 100];                                % leader initial [X Y]
RD1 = [100;  100; 0];  RD2 = [100; -100; 0];  % Table 1, Table 2
P1  = XL0 - RD1(1:2)';  P2 = XL0 - RD2(1:2)'; % (-100,0), (-100,200)
E1  = [-(KX(1)*RD1(1)+KX(3)*V0)/KX(2); -(KY(1)*RD1(2))/KY(2); 0; 0; 0];
E2  = [-(KX(1)*RD2(1)+KX(3)*V0)/KX(2); -(KY(1)*RD2(2))/KY(2); 0; 0; 0];

if ~exist('scen','var'), scen = 1; end
tt = (0:0.1:300)';
V = V0*ones(size(tt));
psi = zeros(size(tt));
h = h0*ones(size(tt));
switch scen
    case 1
        V = V0 + 0.2*min(tt, 100);                                  % 5.1.1: +20 m/s ramp over 100 s
    case 2
        h = h0 + 50 * min(1, max(0, (tt - 20) / 12.5));             % 5.1.2: +50 m ramp over 12.5 s (4 m/s)
    case 3
        psi = deg2rad(60) * min(1, max(0, (tt - 20) / 90));         % 5.1.3: +60 deg ramp over 90 s
    case 4
        V   = V0 + 10 * min(1, max(0, (tt - 20) / 45));             % 5.1.4: combined smooth ramps
        h   = h0 + 100 * min(1, max(0, (tt - 20) / 45));
        psi = deg2rad(90) * min(1, max(0, (tt - 20) / 45)) + ...
              deg2rad(90) * min(1, max(0, (tt - 70) / 45));
end
LCMD = timeseries([V psi h], tt);
