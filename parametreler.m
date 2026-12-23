%% parametreler.m  -  JGB37-520 12 V 1000 rpm konveyor modeli (katalog ve kabul degerleri)
V    = 12;        % besleme [V]
N    = 6.25;      % reduktor orani
R    = 10;        % sargi direnci [ohm]  (12 V / 1.2 A durma akimi, dogrula)
K    = 0.0175;    % tork = EMK sabiti [N*m/A] = [V*s/rad]
L    = 3e-3;      % enduktans [H] (kabul)
Jm   = 3e-6;      % rotor ataleti [kg*m^2] (kabul)
bm   = 2.8e-6;    % motor surtunmesi [N*m*s/rad]
eta  = 0.45;      % reduktor verimi
r    = 0.01;      % merdane yaricapi [m]
mR   = 0.05;      % merdane kutlesi (her biri) [kg]
mB   = 0.10;      % bant [kg]
mP   = 0.20;      % urun [kg]
bL   = 1e-4;      % bant ve rulman surtunmesi, merdane tarafi [N*m*s/rad]
mu   = 0.4;       % urun-bant surtunmesi
g    = 9.81;
Tc   = 5e-4;      % Coulomb surtunmesi [N*m] (Simulink dogrusal olmayan test)
vref = 0.5;       % hiz referansi [m/s]
Ts   = 0.01;      % ornekleme suresi [s]

% Motor miline yansitilmis atalet ve surtunme
JR  = 0.5*mR*r^2;                 % bir merdane (dolu silindir)
JL  = 2*JR + (mB + mP)*r^2;       % yuk tarafi atalet
Jeq = Jm + JL/N^2;
beq = bm + bL/N^2;
