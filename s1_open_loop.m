% Motor model and open-loop response (48 V step)
clc; clear; close all;

% ---- Maxon RE 35 (273755) datasheet parameters, SI units ----
V  = 48;            % nominal voltage      [V]
R  = 3.09;          % terminal resistance  [ohm]
L  = 0.87e-3;       % terminal inductance  [H]
Kt = 62.2e-3;       % torque constant      [N.m/A]
Ke = Kt;            % back-EMF constant    [V.s/rad]
J  = 65.0e-7;       % rotor inertia        [kg.m^2]
I0 = 77e-3;         % no-load current      [A]
n0 = 7270;          % no-load speed        [rpm]

% ---- Estimate viscous friction from no-load point ----
w0 = n0*2*pi/60;    % no-load speed [rad/s]
b  = Kt*I0/w0;      % friction coefficient [N.m.s/rad]
K  = Kt;            % Kt = Ke = K in SI
fprintf('w0 = %.2f rad/s, b = %.3e N.m.s/rad\n', w0, b);

% ---- Open-loop transfer function ----
s = tf('s');
P = K / ((J*s + b)*(L*s + R) + K^2);
disp('Open-loop transfer function P(s):'); P

% ---- State-space model ----
A = [-b/J, K/J;
     -K/L, -R/L];
Bm = [0; 1/L]; Cm = [1 0]; Dm = 0;
sys_ss = ss(A, Bm, Cm, Dm);
disp('State matrix eigenvalues:'); eig(A)

% ---- Open-loop step response (48 V input) ----
figure; step(V*P); grid on;
title('Open-Loop Step Response of RE 35 Motor');
xlabel('Time (s)'); ylabel('Angular Speed (rad/s)');

info_open = stepinfo(V*P);
poles_open = pole(P);
dc_gain    = dcgain(P);
fprintf('Rise time      = %.4f s\n', info_open.RiseTime);
fprintf('Settling time = %.4f s\n', info_open.SettlingTime);
fprintf('Overshoot      = %.2f %%\n', info_open.Overshoot);
fprintf('DC gain        = %.3f rad/s/V\n', dc_gain);
fprintf('SS speed @48V = %.2f rad/s\n', dc_gain*V);
disp('Open-loop poles:'); poles_open
