% PID controller, and open loop against closed loop
clc; clear; close all;
R=3.09; L=0.87e-3; Kt=62.2e-3; J=65.0e-7;
I0=77e-3; V = 48; n0=7270; w0=n0*2*pi/60; b=Kt*I0/w0; K=Kt;
s = tf('s');
P = K / ((J*s + b)*(L*s + R) + K^2);

% ---- PID gains ----
Kp = 0.12; Ki = 30; Kd = 1.0e-5;
C = pid(Kp, Ki, Kd);
T = feedback(C*P, 1);

figure; step(T); grid on;
title('Closed-Loop Step Response with PID');
xlabel('Time (s)'); ylabel('Normalized Speed');
info_pid = stepinfo(T);
fprintf('Rise time      = %.5f s\n', info_pid.RiseTime);
fprintf('Settling time = %.5f s\n', info_pid.SettlingTime);
fprintf('Overshoot      = %.4f %%\n', info_pid.Overshoot);
disp('Closed-loop poles:'); pole(T)

% ---- Overlay open vs closed loop ----
ref = w0;
[yo,to] = step(V*P);
[yc,tc] = step(ref*T);
figure; hold on; grid on;
plot(to,yo,'b','LineWidth',1.3);
plot(tc,yc,'r','LineWidth',1.3);
yline(ref,'--k');
legend('Open-Loop','Closed-Loop PID','Reference','Location','SouthEast');
title('Open-Loop vs Closed-Loop Response');
xlabel('Time (s)'); ylabel('Angular Speed (rad/s)'); xlim([0 0.03]);
