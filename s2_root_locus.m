% Root locus of the motor
clc; clear; close all;
R=3.09; L=0.87e-3; Kt=62.2e-3; J=65.0e-7;
I0=77e-3; n0=7270; w0=n0*2*pi/60; b=Kt*I0/w0; K=Kt;
s = tf('s');
P = K / ((J*s + b)*(L*s + R) + K^2);
figure; rlocus(P); grid on;
title('Root Locus of the RE 35 DC Motor');
disp('Open-loop poles:'); pole(P)
