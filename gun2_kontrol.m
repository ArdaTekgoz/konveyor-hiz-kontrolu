%% gun2_kontrol.m  -  P ve PI (kutup sifirlama) tasarimi, Routh, kok yer egrisi, Bode
clear; clc; close all;
parametreler;
if ~exist('grafikler','dir'), mkdir grafikler; end

s  = tf('s');
G  = (r/N)*K / ((Jeq*s + beq)*(L*s + R) + K^2);           % v / Va
Gd = -(r/N)*(L*s + R) / ((Jeq*s + beq)*(L*s + R) + K^2);  % v / TL'
TL = mu*mP*g*r/(eta*N);                                   % urun yuku [N*m]
Kdc = dcgain(G);
p   = pole(G);  tau = -1/max(p);                          % baskin zaman sabiti

%% 1) Sadece P kontrol: kalici hata
Kp_P = 20;
ess  = 1/(1 + Kp_P*Kdc);
fprintf('P kontrol Kp=%g: kalici hata = %%%.1f (v = %.3f m/s)\n', Kp_P, 100*ess, vref*(1-ess));

%% 2) PI tasarimi: kutup sifirlama (Ki/Kp = 1/tau)
tcl_list = [0.07 0.05];
t  = (0:1e-3:2)';
td = (0:1e-3:1.5)';                       % bozucu cevabi icin zaman (t=0 -> urun dususu)
fprintf('\n%-10s %7s %7s %7s %7s %8s %8s %9s\n', 'tcl[s]','Kp','Ki','asma%','ts[s]','umax[V]','dusus%','toparl[s]');
for k = 1:numel(tcl_list)
    tcl = tcl_list(k);
    Kp  = tau/(Kdc*tcl);
    Ki  = Kp/tau;
    C   = pid(Kp, Ki);
    T   = feedback(C*G, 1);               % referans -> hiz
    S   = feedback(1, C*G);               % duyarlilik
    info = stepinfo(vref*T, 'SettlingTimeThreshold', 0.02);
    U   = vref*C*S;                       % referans -> kontrol isareti
    umax = max(step(U, t));
    yd  = TL*step(minreal(Gd*S), td);     % urun dusmesi, hiz sapmasi
    dusus = 100*max(abs(yd))/vref;
    idx = find(abs(yd) > 0.01*vref, 1, 'last');   % %1 bandina giris
    toparl = td(min(idx+1, numel(td)));
    fprintf('%-10.2f %7.1f %7.0f %7.1f %7.2f %8.1f %8.1f %9.2f\n', ...
        tcl, Kp, Ki, info.Overshoot, info.SettlingTime, umax, dusus, toparl);
    PI(k).Kp = Kp; PI(k).Ki = Ki; PI(k).C = C; PI(k).T = T; PI(k).S = S; PI(k).yd = yd; %#ok<SAGROW>
end

%% 3) Routh: karakteristik denklem a3 s^3 + a2 s^2 + (a1 + k*Kp) s + k*Ki = 0
a3 = Jeq*L;  a2 = Jeq*R + beq*L;  a1 = R*beq + K^2;  kk = (r/N)*K;
fprintf('\nRouth sinirlari (Ki < a2*(a1+k*Kp)/(a3*k)):\n');
for Kp = [PI(1).Kp 56.5]
    Kimax = a2*(a1 + kk*Kp)/(a3*kk);
    % dogrulama: sinira cok yakin Ki'de en buyuk kok gercek kismi ~ 0 olmali
    rt = roots([a3, a2, a1 + kk*Kp, kk*0.999*Kimax]);
    fprintf('  Kp = %5.1f  ->  Ki < %.0f   (0.999*Kimax icin max Re(kok) = %.2f)\n', Kp, Kimax, max(real(rt)));
end

%% 4) Grafikler
figure('Name','P ve PI basamak');
step(vref*feedback(Kp_P*G,1), vref*PI(1).T, vref*PI(2).T, 1); grid on
legend('P (Kp=20)','PI tcl=0.07','PI tcl=0.05','Location','southeast'); title('Referans basamagi 0.5 m/s');
saveas(gcf, 'grafikler/g2_basamak.png');

figure('Name','Urun dusmesi');
plot(td, 0.5+PI(1).yd, td, 0.5+PI(2).yd, td, 0.5*ones(size(td)), 'k--'); grid on
legend('PI tcl=0.07','PI tcl=0.05','hedef'); xlabel('t [s] (urun t=0)'); ylabel('v [m/s]');
title('Urun dusunce hiz'); saveas(gcf, 'grafikler/g2_bozucu.png');

figure('Name','Kok yer egrisi');
Ltest = G*(s + 1/tau)/s;                  % PI sifiri sabit, kazanc Kp degisir
subplot(1,2,1); rlocus(Ltest); grid on; title('Tam gorunum');
subplot(1,2,2); rlocus(Ltest); grid on; title('Yakin plan (yavas kutuplar)');
xlim([-40 5]); ylim([-15 15]);
saveas(gcf, 'grafikler/g2_rlocus.png');

figure('Name','Bode PI'); margin(PI(1).C*G); grid on
saveas(gcf, 'grafikler/g2_bode.png');
[Gm, Pm, Wcg, Wcp] = margin(PI(1).C*G);
fprintf('\nPI (tcl=0.07): GM = %.1f dB, PM = %.1f deg (w=%.1f rad/s)\n', 20*log10(Gm), Pm, Wcp);

figure('Name','pzmap'); pzmap(PI(1).T); grid on
saveas(gcf, 'grafikler/g2_pzmap.png');
