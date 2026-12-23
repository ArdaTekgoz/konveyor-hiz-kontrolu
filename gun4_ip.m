%% gun4_ip.m  -  I-P tasarimi (kutup yerlestirme) ve PI ile karsilastirma
clear; clc; close all;
parametreler;
if ~exist('grafikler','dir'), mkdir grafikler; end

s  = tf('s');
G  = (r/N)*K / ((Jeq*s + beq)*(L*s + R) + K^2);           % v / Va
Gd = -(r/N)*(L*s + R) / ((Jeq*s + beq)*(L*s + R) + K^2);  % v / TL'
TL = mu*mP*g*r/(eta*N);
Kdc = dcgain(G);  p = pole(G);  tau = -1/max(p);

t  = (0:1e-3:2)';
td = (0:1e-3:1.5)';

%% 1) I-P tasarimi: u = Ki/s*(v* - v) - Kp*v ,  tau s^2 + (1+Kdc Kp) s + Kdc Ki = 0
zeta = 1;  wn = 25;
Kp2 = (2*zeta*wn*tau - 1)/Kdc;
Ki2 = wn^2*tau/Kdc;
fprintf('I-P: zeta=%g, wn=%g rad/s  ->  Kp = %.1f, Ki = %.0f\n', zeta, wn, Kp2, Ki2);

C2 = Kp2 + Ki2/s;                       % kapali cevrim karakteristigi icin PI gibi gorunur
S2 = feedback(1, C2*G);
T2 = minreal((Ki2/s)*G/(1 + C2*G));     % referans -> hiz (P kolu yalniz olcumde)
U2 = minreal((Ki2/s)/(1 + C2*G));       % referans -> kontrol isareti
fprintf('I-P kapali cevrim kutuplari (tam model): '); disp(sort(pole(T2))');

%% 2) PI (Gun 2-3) ayni bicimde
tcl_list = [0.07 0.05];
for k = 1:numel(tcl_list)
    Kp = tau/(Kdc*tcl_list(k));  Ki = Kp/tau;
    C  = Kp + Ki/s;  Sx = feedback(1, C*G);
    P(k).ad = sprintf('PI tcl=%.2f', tcl_list(k));
    P(k).Kp = Kp; P(k).Ki = Ki;
    P(k).T = feedback(C*G, 1); P(k).U = C*Sx; P(k).S = Sx;
end
P(3).ad = 'I-P (zeta=1, wn=25)'; P(3).Kp = Kp2; P(3).Ki = Ki2;
P(3).T = T2; P(3).U = U2; P(3).S = S2;

%% 3) Karsilastirma tablosu
fprintf('\n%-22s %6s %6s %6s %7s %8s %8s %9s\n','Tasarim','Kp','Ki','asma%','ts[s]','umax[V]','dusus%','toparl[s]');
for k = 1:3
    info = stepinfo(vref*P(k).T, 'SettlingTimeThreshold', 0.02);
    umax = max(step(vref*P(k).U, t));
    yd   = TL*step(minreal(Gd*P(k).S), td);
    dusus = 100*max(abs(yd))/vref;
    idx  = find(abs(yd) > 0.01*vref, 1, 'last');
    toparl = td(min(idx+1, numel(td)));
    fprintf('%-22s %6.1f %6.0f %6.1f %7.2f %8.1f %8.1f %9.2f\n', P(k).ad, P(k).Kp, P(k).Ki, info.Overshoot, info.SettlingTime, umax, dusus, toparl);
    P(k).yd = yd; P(k).y = vref*step(P(k).T, t); P(k).u = vref*step(P(k).U, t);
end

%% 4) Kararlilik: Routh siniri ve marjlar (I-P)
a3 = Jeq*L;  a2 = Jeq*R + beq*L;  a1 = R*beq + K^2;  kk = (r/N)*K;
Kimax = a2*(a1 + kk*Kp2)/(a3*kk);
fprintf('\nI-P Routh siniri: Ki < %.0f  (tasarim Ki = %.0f)\n', Kimax, Ki2);
[Gm, Pm, ~, Wcp] = margin(C2*G);
fprintf('I-P: GM = %.1f dB, PM = %.1f deg (w = %.1f rad/s)\n', 20*log10(Gm), Pm, Wcp);

%% 5) Grafikler
figure('Name','Referans cevabi');
plot(t, P(1).y, t, P(2).y, t, P(3).y, 'LineWidth',1.2); grid on; yline(vref,'k--');
legend(P.ad,'Location','southeast'); xlabel('t [s]'); ylabel('v [m/s]'); xlim([0 1]);
title('Referans basamagi 0.5 m/s'); saveas(gcf,'grafikler/g4_referans.png');

figure('Name','Urun dusmesi');
hold on; for k=1:3, plot(td, vref+P(k).yd, 'LineWidth',1.2); end
yline(vref,'k--'); yline(0.95*vref,'r:'); grid on; xlim([0 1]);
legend(P(1).ad,P(2).ad,P(3).ad,'hedef','-%5 siniri','Location','southeast');
xlabel('t [s] (urun t=0)'); ylabel('v [m/s]'); title('Urun dusunce hiz');
saveas(gcf,'grafikler/g4_bozucu.png');

figure('Name','Kontrol isareti');
plot(t, P(1).u, t, P(2).u, t, P(3).u, 'LineWidth',1.2); grid on; yline(12,'r--','12 V siniri');
legend(P.ad); xlabel('t [s]'); ylabel('u [V]'); xlim([0 1]);
title('Referans basamagi: kontrol isareti (doymasiz dogrusal model)');
saveas(gcf,'grafikler/g4_u.png');

figure('Name','Bode I-P'); margin(C2*G); grid on; saveas(gcf,'grafikler/g4_bode.png');
