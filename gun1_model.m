%% gun1_model.m  -  G(s), Gd(s), durum uzayi, acik cevrim ve elle kontrol
clear; clc; close all;
parametreler;

s  = tf('s');
G  = (r/N)*K / ((Jeq*s + beq)*(L*s + R) + K^2);        % v / Va
Gd = -(r/N)*(L*s + R) / ((Jeq*s + beq)*(L*s + R) + K^2); % v / TL'

A = [-R/L, -K/L; K/Jeq, -beq/Jeq];
B = [1/L; 0];  C = [0, r/N];  D = 0;
sys = ss(A, B, C, D);

% Urun dusmesi yuku
F  = mu*mP*g;
TL = F*r/(eta*N);

% Basit (1. derece) model
Kdc = dcgain(G);
p   = pole(G);
tau = -1/max(p);                       % baskin zaman sabiti
Kdc_el = (r/N)*K/(R*beq + K^2);        % elle formul
tau_el = R*Jeq/(R*beq + K^2);

% Acik cevrim: 6.4 V, urun t = 1 s'de
u0 = vref/Kdc;
fprintf('JL = %.3g, JL/N^2 = %.3g, Jeq = %.3g, beq = %.3g\n', JL, JL/N^2, Jeq, beq);
fprintf('Kutuplar: %.2f ve %.1f rad/s\n', p(1), p(2));
fprintf('tau = %.1f ms (elle %.1f ms), Kdc = %.4f (elle %.4f) (m/s)/V\n', 1e3*tau, 1e3*tau_el, Kdc, Kdc_el);
fprintf('12 V hiz = %.2f m/s, 0.5 m/s icin u = %.2f V\n', 12*Kdc, u0);
fprintf('F = %.2f N, TL'' = %.2e N*m\n', F, TL);
dv = TL*dcgain(Gd);
fprintf('Kontrolsuz hiz dususu = %.3f m/s (%%%.0f)\n', -dv, -100*dv/vref);

t = (0:1e-3:2)';
v1 = u0*step(G, t);
t2 = (0:1e-3:1)';
v2 = [zeros(1000,1); TL*step(Gd, t2)];   % urun t = 1 s'de
v  = v1 + v2(1:numel(t));
figure; plot(t, v); grid on; yline(vref,'--');
xlabel('t [s]'); ylabel('v [m/s]'); title('Acik cevrim: 6.4 V, urun t = 1 s');
figure; pzmap(G); grid on;
