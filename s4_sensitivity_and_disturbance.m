% What happens if the inertia, the resistance or the load changes
clc; clear; close all;
R=3.09; L=0.87e-3; Kt=62.2e-3; J=65.0e-7;
I0=77e-3; n0=7270; w0=n0*2*pi/60; b=Kt*I0/w0; K=Kt;
Kp=0.12; Ki=30; Kd=1.0e-5;
makeP = @(Jv,Rv) Kt/((Jv*tf('s')+b)*(L*tf('s')+Rv)+K^2);
C = pid(Kp,Ki,Kd);

% ---- Sensitivity: vary J by +-20% ----
fprintf('--- Sensitivity to J (closed loop) ---\n');
for f = [0.8 1.0 1.2]
    T = feedback(C*makeP(J*f,R),1); i = stepinfo(T);
    fprintf('J*%.1f: OS=%.2f%%, settle=%.5f s\n', f, i.Overshoot, i.SettlingTime);
end

% ---- Sensitivity: vary R by +-20% (DC gain) ----
fprintf('--- Sensitivity to R (DC gain) ---\n');
for f = [0.8 1.0 1.2]
    Pv = makeP(J,R*f);
    fprintf('R*%.1f: DCgain=%.3f, ss@48V=%.1f rad/s\n', f, dcgain(Pv), dcgain(Pv)*48);
end

% ---- Disturbance rejection ----
P_va = tf(Kt,[J*L, J*R+b*L, b*R+K^2]);         % speed / Va
P_td = tf([L R],[J*L, J*R+b*L, b*R+K^2]);      % speed / load torque (open loop)
Cpid = tf([Kd Kp Ki],[1 0]);
S    = feedback(1, Cpid*P_va);                 % sensitivity
Tdist = minreal(P_td*S);                       % closed-loop dist -> speed
Td = 0.05;                                     % 0.05 N.m load step
[yc,tc] = step(Td*Tdist);
[yo,to] = step(Td*P_td);
figure; hold on; grid on;
plot(tc,yc,'r','LineWidth',1.3);
plot(to,yo,'b','LineWidth',1.3);
legend('Closed-Loop (PID)','Open-Loop','Location','SouthEast');
title('Speed Deviation from 0.05 N\cdotm Load Step');
xlabel('Time (s)'); ylabel('Speed deviation (rad/s)');
fprintf('Closed-loop peak dip      = %.2f rad/s\n', max(abs(yc)));
fprintf('Closed-loop final error   = %.4f rad/s\n', yc(end));
fprintf('Open-loop permanent droop = %.2f rad/s\n', yo(end));
