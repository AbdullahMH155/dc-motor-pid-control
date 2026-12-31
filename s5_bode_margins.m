% Bode plot, stability margins and bandwidth
clc; clear; close all;
R=3.09; L=0.87e-3; Kt=62.2e-3; J=65.0e-7;
I0=77e-3; n0=7270; w0=n0*2*pi/60; b=Kt*I0/w0; K=Kt;
s = tf('s');
P = K / ((J*s + b)*(L*s + R) + K^2);

Kp = 0.12; Ki = 30; Kd = 1.0e-5;
C = pid(Kp, Ki, Kd);
L_loop = C*P;

figure; margin(L_loop); grid on;
title('Bode Plot of the Loop Transfer Function C(s)P(s)');

[Gm, Pm, Wcg, Wcp] = margin(L_loop);
fprintf('Gain margin = %.2f dB\n', 20*log10(Gm));
fprintf('Phase margin = %.2f deg at wc = %.1f rad/s\n', Pm, Wcp);

T = feedback(C*P, 1);
bw = bandwidth(T);
fprintf('Closed-loop bandwidth = %.1f rad/s\n', bw);
