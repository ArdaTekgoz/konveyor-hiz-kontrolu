%% agirlik_siniri.m  -  I-P tasarimi icin urun kutlesi siniri (dusus <= %5, toparlanma <= 0.3 s, u <= 12 V)
% Kazanclar nominal (R=10, mP=0.2) modelden sabit; R in {8,10,12} icin mP taranir.
clear; clc;
parametreler;
s = tf('s');
P0 = struct('N',N,'R',R,'K',K,'L',L,'Jm',Jm,'bm',bm,'eta',eta,'r',r,'mR',mR,'mB',mB,'bL',bL,'mu',mu,'g',g);

[G0,~,~,Kdc0,tau0] = plant_kur(R, mP, P0);
Kp = (2*25*tau0 - 1)/Kdc0;  Ki = 625*tau0/Kdc0;
C  = Kp + Ki/s;
td = (0:1e-3:1.5)';  t = (0:1e-3:2)';

mlist = 0.05:0.01:0.60;
fprintf('I-P (Kp=%.1f, Ki=%.0f) sabit. Dusus <= %%5, toparlanma <= 0.3 s, umax <= 12 V\n\n', Kp, Ki);
fprintf('%4s | %-28s | %-28s\n','R','en buyuk mP (dusus<=%5)','en buyuk mP (tum hedefler)');
for Rx = [8 10 12]
    ok_d = false(size(mlist)); ok_all = false(size(mlist)); dus = zeros(size(mlist));
    for i = 1:numel(mlist)
        [Gx, Gdx, TLx] = plant_kur(Rx, mlist(i), P0);
        S  = feedback(1, C*Gx);
        yd = TLx*step(minreal(Gdx*S), td);
        dus(i) = 100*max(abs(yd))/vref;
        idx = find(abs(yd) > 0.01*vref, 1, 'last'); if isempty(idx), toparl = 0; else, toparl = td(min(idx+1, numel(td))); end
        U = minreal((Ki/s)/(1 + C*Gx));  umax = max(step(vref*U, t));
        T = minreal((Ki/s)*Gx/(1 + C*Gx));  info = stepinfo(vref*T,'SettlingTimeThreshold',0.02);
        ok_d(i)   = dus(i) <= 5;
        ok_all(i) = ok_d(i) && toparl <= 0.3 && umax <= 12 && info.Overshoot <= 5 && info.SettlingTime <= 0.5;
    end
    a = mlist(find(ok_d,   1, 'last'));  b = mlist(find(ok_all, 1, 'last'));
    fprintf('%4g | %-28s | %-28s\n', Rx, sprintf('%.2f kg', a), sprintf('%.2f kg', b));
end

function [G, Gd, TL, Kdc, tau] = plant_kur(Rx, mPx, P)
    s  = tf('s');
    JL  = 2*(0.5*P.mR*P.r^2) + (P.mB + mPx)*P.r^2;
    Jeq = P.Jm + JL/P.N^2;  beq = P.bm + P.bL/P.N^2;
    den = (Jeq*s + beq)*(P.L*s + Rx) + P.K^2;
    G   = (P.r/P.N)*P.K/den;
    Gd  = -(P.r/P.N)*(P.L*s + Rx)/den;
    TL  = P.mu*mPx*P.g*P.r/(P.eta*P.N);
    Kdc = dcgain(G);  p = pole(G);  tau = -1/max(p);
end
