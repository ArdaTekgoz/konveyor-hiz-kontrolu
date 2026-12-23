%% gun5_duyarlilik.m  -  Duyarlilik (R, urun kutlesi) ve ayrik zaman (Ts = 10, 20 ms)
% Kontrolcu kazanclari NOMINAL modelden hesaplanir ve sabit tutulur;
% plant (R, mP) degistirilir. Boylece katalog belirsizligine karsi saglamlik gorulur.
clear; clc; close all;
parametreler;
if ~exist('grafikler','dir'), mkdir grafikler; end
s = tf('s');
P0 = struct('N',N,'R',R,'K',K,'L',L,'Jm',Jm,'bm',bm,'eta',eta,'r',r,'mR',mR,'mB',mB,'bL',bL,'mu',mu,'g',g);

%% Nominal plant ve kontrolcu kazanclari
[G0, ~, ~, Kdc0, tau0] = plant_kur(R, mP, P0);
% PI (kutup sifirlama, tcl = 0.07) ve I-P (zeta = 1, wn = 25)
tcl = 0.07;
PIk = [tau0/(Kdc0*tcl),  tau0/(Kdc0*tcl)/tau0];             % [Kp Ki]
zeta = 1; wn = 25;
IPk = [(2*zeta*wn*tau0 - 1)/Kdc0,  wn^2*tau0/Kdc0];         % [Kp Ki]
fprintf('Nominal kazanclar:  PI  Kp=%.1f Ki=%.0f   |   I-P  Kp=%.1f Ki=%.0f\n\n', PIk, IPk);

%% 1) Duyarlilik: R in {8,10,12}, mP in {0.1,0.2,0.4}
Rlist  = [8 10 12];
mPlist = [0.1 0.2 0.4];
tasarim = {'PI', PIk; 'I-P', IPk};
hedef = struct('asma',5, 'ts',0.5, 'dusus',5, 'toparl',0.3, 'umax',12, 'PM',45);

fprintf('Hedefler: asma<=%g%%, ts<=%gs, dusus<=%g%%, toparl<=%gs, umax<=%gV, PM>=%gdeg\n', ...
    hedef.asma, hedef.ts, hedef.dusus, hedef.toparl, hedef.umax, hedef.PM);
for d = 1:2
    ad = tasarim{d,1}; kz = tasarim{d,2};
    fprintf('\n=== %s (Kp=%.1f, Ki=%.0f) sabit ===\n', ad, kz(1), kz(2));
    fprintf('%4s %5s | %6s %6s %7s %8s %7s %6s | %s\n', 'R','mP','asma%','ts[s]','dusus%','toparl','umax','PM','hedefler');
    gecen = 0; toplam = 0;
    for Rx = Rlist
        for mx = mPlist
            [Gx, Gdx, TLx] = plant_kur(Rx, mx, P0);
            m = olcut(Gx, Gdx, TLx, kz, d==2, vref);
            ok = m.asma<=hedef.asma && m.ts<=hedef.ts && m.dusus<=hedef.dusus && ...
                 m.toparl<=hedef.toparl && m.umax<=hedef.umax && m.PM>=hedef.PM;
            toplam = toplam + 1; gecen = gecen + ok;
            fprintf('%4g %5.2f | %6.1f %6.2f %7.1f %8.2f %7.1f %6.1f | %s\n', Rx, mx, ...
                m.asma, m.ts, m.dusus, m.toparl, m.umax, m.PM, tf_ok(ok));
        end
    end
    fprintf('--> %d / %d durumda tum hedefler saglandi\n', gecen, toplam);
end

% Bozucu cevaplarini grafikte goster (R degisimi, mP = 0.2) ve (mP degisimi, R = 10)
td = (0:1e-3:1.5)';
figure('Name','Duyarlilik: bozucu cevabi', 'Position',[100 100 1100 450]);
for d = 1:2
    kz = tasarim{d,2};
    subplot(1,2,d); hold on
    for Rx = Rlist
        for mx = [0.1 0.4]
            [Gx, Gdx, TLx] = plant_kur(Rx, mx, P0);
            C = kz(1) + kz(2)/s; Sx = feedback(1, C*Gx);
            plot(td, vref + TLx*step(minreal(Gdx*Sx), td));
        end
    end
    yline(vref,'k--'); yline(0.95*vref,'r:'); grid on; xlim([0 1]);
    title([tasarim{d,1} ': R=8,10,12; mP=0.1,0.4']); xlabel('t [s]'); ylabel('v [m/s]');
end
saveas(gcf,'grafikler/g5_duyarlilik.png');

%% 2) Ayrik zaman: nominal plant, Ts = 5, 10, 20, 50 ms (I-P)
fprintf('\n=== Ayrik zaman (nominal, I-P, ileri Euler integrator, ZOH plant) ===\n');
fprintf('%-8s | %6s %6s %7s %8s %7s %6s %10s\n','Ts','asma%','ts[s]','dusus%','toparl','umax','PM','maks|kutup|');
[G, Gd, TL] = plant_kur(R, mP, P0);
Tlist = [0.005 0.01 0.02 0.05];
figure('Name','Ayrik zaman'); hold on
tt = (0:1e-3:1)';
Tc = minreal((IPk(2)/s)*G/(1 + (IPk(1)+IPk(2)/s)*G));
plot(tt, vref*step(Tc, tt), 'k', 'LineWidth',1.5, 'DisplayName','surekli');
for Tsx = Tlist
    z  = tf('z', Tsx);
    Gz = c2d(G, Tsx, 'zoh');  Gdz = c2d(Gd, Tsx, 'zoh');
    Iz = IPk(2)*Tsx/(z-1);                  % ileri Euler integrator
    Cz = IPk(1) + Iz;
    Tz = minreal(Iz*Gz/(1 + Cz*Gz));
    Uz = minreal(Iz/(1 + Cz*Gz));
    Sz = 1/(1 + Cz*Gz);
    [y,  ty ] = step(vref*Tz, 1.5);
    [yd, tyd] = step(TL*minreal(Gdz*Sz), 1.5);
    info = stepinfo(vref*Tz, 'SettlingTimeThreshold', 0.02);
    umax = max(step(vref*Uz, 1.5));
    dusus = 100*max(abs(yd))/vref;
    idx = find(abs(yd) > 0.01*vref, 1, 'last'); toparl = tyd(min(idx+1, numel(tyd)));
    [~, Pm] = margin(Cz*Gz);
    fprintf('%-8s | %6.1f %6.2f %7.1f %8.2f %7.1f %6.1f %10.3f\n', sprintf('%g ms',1e3*Tsx), ...
        info.Overshoot, info.SettlingTime, dusus, toparl, umax, Pm, max(abs(pole(Tz))));
    stairs(ty, y, 'DisplayName', sprintf('Ts = %g ms', 1e3*Tsx));
end
grid on; legend('Location','southeast'); xlim([0 0.6]); xlabel('t [s]'); ylabel('v [m/s]');
title('I-P referans cevabi: surekli ve ayrik'); saveas(gcf,'grafikler/g5_ayrik.png');

%% ---------- yerel fonksiyonlar ----------
function [G, Gd, TL, Kdc, tau] = plant_kur(Rx, mPx, P)
    s  = tf('s');
    JL  = 2*(0.5*P.mR*P.r^2) + (P.mB + mPx)*P.r^2;
    Jeq = P.Jm + JL/P.N^2;
    beq = P.bm + P.bL/P.N^2;
    den = (Jeq*s + beq)*(P.L*s + Rx) + P.K^2;
    G   = (P.r/P.N)*P.K/den;
    Gd  = -(P.r/P.N)*(P.L*s + Rx)/den;
    TL  = P.mu*mPx*P.g*P.r/(P.eta*P.N);
    Kdc = dcgain(G);  p = pole(G);  tau = -1/max(p);
end

function m = olcut(G, Gd, TL, kz, ip, vref)
    s  = tf('s');
    C  = kz(1) + kz(2)/s;
    S  = feedback(1, C*G);
    if ip
        T = minreal((kz(2)/s)*G/(1 + C*G));  U = minreal((kz(2)/s)/(1 + C*G));
    else
        T = feedback(C*G, 1);                U = C*S;
    end
    t  = (0:1e-3:2)'; td = (0:1e-3:1.5)';
    info = stepinfo(vref*T, 'SettlingTimeThreshold', 0.02);
    m.asma = info.Overshoot;  m.ts = info.SettlingTime;
    m.umax = max(step(vref*U, t));
    yd = TL*step(minreal(Gd*S), td);
    m.dusus = 100*max(abs(yd))/vref;
    idx = find(abs(yd) > 0.01*vref, 1, 'last');
    m.toparl = td(min(idx+1, numel(td)));
    [~, m.PM] = margin(C*G);
    if isnan(m.ts) || isinf(m.ts), m.ts = 9.99; end
end

function s = tf_ok(ok)
    if ok, s = 'tamam'; else, s = 'ISKA'; end
end
