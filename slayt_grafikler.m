%% slayt_grafikler.m  -  Sunum icin acik temali grafikler ve veri.json uretir (slayt\ klasorune)
clear; clc; close all;
parametreler;
out_dir = fullfile(pwd,'slayt'); if ~exist(out_dir,'dir'), mkdir(out_dir); end
s = tf('s');

% Renkler
cP  = [0.50 0.55 0.58];   % P
cPI = [0.18 0.42 0.87];   % PI 0.07
cP2 = [0.12 0.54 0.62];   % PI 0.05
cIP = [0.90 0.49 0.13];   % I-P
cK  = [0.15 0.15 0.20];   % koyu cizgiler
W = 720; Hh = 410;       % piksel

% ---- plant ve tasarimlar ----
G  = (r/N)*K / ((Jeq*s + beq)*(L*s + R) + K^2);
Gd = -(r/N)*(L*s + R) / ((Jeq*s + beq)*(L*s + R) + K^2);
TL = mu*mP*g*r/(eta*N);  Kdc = dcgain(G);  p = pole(G);  tau = -1/max(p);
t  = (0:1e-3:2)';  td = (0:1e-3:1.5)';

mk = @() themed(figure('Color','w','Position',[100 100 W Hh],'Visible','off'));
st = @(ax) set(ax,'FontName','Calibri','FontSize',16,'LineWidth',1,'Box','off','GridAlpha',0.25,'XGrid','on','YGrid','on','Color','w');
sv = @(f,ad) exportgraphics(f, fullfile(out_dir, ad), 'Resolution',200, 'BackgroundColor','white');

%% 1) Acik cevrim: 6.43 V, urun t = 1 s
u0 = vref/Kdc;
v1 = u0*step(G, t);  v2 = [zeros(1000,1); TL*step(Gd, (0:1e-3:1)')];  v = v1 + v2(1:numel(t));
f = mk(); ax = axes(f); hold(ax,'on');
plot(ax, t, v, 'Color', cPI, 'LineWidth', 2.5); yline(ax, vref, '--', 'Color', cK, 'LineWidth', 1.2);
annotation_txt = strrep(sprintf('%%%.0f düşüş (%.3f m/s)', 100*TL*abs(dcgain(Gd))/vref, TL*abs(dcgain(Gd))), '.', ',');
text(ax, 1.12, 0.45, annotation_txt, 'FontName','Calibri','FontSize',17,'Color',[0.75 0.2 0.15],'FontWeight','bold');
text(ax, 1.02, 0.545, 'ürün düştü', 'FontName','Calibri','FontSize',15,'Color',cK);
xlabel(ax,'t [s]'); ylabel(ax,'v [m/s]'); ylim(ax,[0 0.6]); st(ax); sv(f,'f_acik.png');

%% 2) P ve PI
Kp_P = 20;  Tp = feedback(Kp_P*G,1);
tcl = [0.07 0.05];
for k = 1:2
    Kp = tau/(Kdc*tcl(k)); Ki = Kp/tau; C = Kp + Ki/s;
    PI(k).Kp = Kp; PI(k).Ki = Ki; PI(k).C = C; PI(k).T = feedback(C*G,1); PI(k).S = feedback(1,C*G); PI(k).U = C*PI(k).S;
end
f = mk(); ax = axes(f); hold(ax,'on');
plot(ax, t, vref*step(Tp,t), 'Color', cP, 'LineWidth', 2.5);
plot(ax, t, vref*step(PI(1).T,t), 'Color', cPI, 'LineWidth', 2.5);
plot(ax, t, vref*step(PI(2).T,t), 'Color', cP2, 'LineWidth', 2.5);
yline(ax, vref, '--', 'Color', cK, 'LineWidth', 1.2);
xlim(ax,[0 1]); ylim(ax,[0 0.6]); xlabel(ax,'t [s]'); ylabel(ax,'v [m/s]');
legend(ax, {'P (Kp = 20)','PI, \tau_{cl} = 0,07 s','PI, \tau_{cl} = 0,05 s'}, 'Location','southeast','Box','off','FontSize',15);
st(ax); sv(f,'f_p_pi.png');

%% 3) Kok yer egrisi (Kp artarken, PI sifiri sabit) ve Bode
Lrl = G*(s + 1/tau)/s;
[Rr, ~] = rlocus(Lrl);
f = mk(); ax = axes(f); hold(ax,'on');
patch(ax, [0 400 400 0], [-1500 -1500 1500 1500], [0.75 0.2 0.15], 'FaceAlpha',0.08, 'EdgeColor','none');
plot(ax, real(Rr)', imag(Rr)', 'Color', cPI, 'LineWidth', 2.5);
plot(ax, [0 -3325.5], [0 0], 'x', 'Color', cK, 'MarkerSize', 12, 'LineWidth', 2);
plot(ax, -1/tau, 0, 'o', 'Color', cK, 'MarkerSize', 9, 'LineWidth', 2);
xline(ax, 0, '-', 'Color', cK, 'LineWidth', 1);
text(ax, 60, 1250, 'kararsız bölge', 'FontName','Calibri','FontSize',15,'Color',[0.75 0.2 0.15]);
xlim(ax,[-3600 400]); ylim(ax,[-1500 1500]); xlabel(ax,'Gerçek eksen [1/s]'); ylabel(ax,'Sanal eksen [1/s]'); st(ax); sv(f,'f_rlocus.png');

w = logspace(0,5,600);  [mg, ph] = bode(PI(1).C*G, w);  mg = squeeze(mg); ph = squeeze(ph);
[~, PMpi, ~, Wpi] = margin(PI(1).C*G);
f = mk(); tl = tiledlayout(f,2,1,'TileSpacing','compact','Padding','compact');
ax1 = nexttile(tl); semilogx(ax1, w, 20*log10(mg), 'Color', cPI, 'LineWidth', 2.5); hold(ax1,'on');
yline(ax1, 0, '--', 'Color', cK); xline(ax1, Wpi, ':', 'Color', cK, 'LineWidth', 1.5); ylabel(ax1,'Genlik [dB]'); st(ax1); ax1.XTickLabel = [];
ax2 = nexttile(tl); semilogx(ax2, w, ph, 'Color', cPI, 'LineWidth', 2.5); hold(ax2,'on');
yline(ax2, -180, '--', 'Color', cK); xline(ax2, Wpi, ':', 'Color', cK, 'LineWidth', 1.5);
text(ax2, Wpi*1.3, -135, strrep(sprintf('PM = %.1f°  (%.1f rad/s)', PMpi, Wpi), '.', ','), 'FontName','Calibri','FontSize',17,'Color',[0.1 0.45 0.25],'FontWeight','bold');
ylim(ax2,[-190 -80]); ylabel(ax2,'Faz [°]'); xlabel(ax2,'Frekans [rad/s]'); st(ax2); sv(f,'f_bode.png');

%% 4) I-P tasarimi ve karsilastirma
zeta = 1; wn = 25;
Kp2 = (2*zeta*wn*tau - 1)/Kdc;  Ki2 = wn^2*tau/Kdc;  C2 = Kp2 + Ki2/s;
S2 = feedback(1, C2*G);  T2 = minreal((Ki2/s)*G/(1 + C2*G));  U2 = minreal((Ki2/s)/(1 + C2*G));
[~, PMip, ~, Wip] = margin(C2*G);
f = mk(); ax = axes(f); hold(ax,'on');
yd1 = TL*step(minreal(Gd*PI(1).S), td); yd2 = TL*step(minreal(Gd*PI(2).S), td); yd3 = TL*step(minreal(Gd*S2), td);
plot(ax, td, vref + yd1, 'Color', cPI, 'LineWidth', 2.5);
plot(ax, td, vref + yd2, 'Color', cP2, 'LineWidth', 2.5);
plot(ax, td, vref + yd3, 'Color', cIP, 'LineWidth', 2.5);
yline(ax, vref, '--', 'Color', cK, 'LineWidth', 1.2); yline(ax, 0.95*vref, ':', 'Color', [0.75 0.2 0.15], 'LineWidth', 2);
text(ax, 0.62, 0.4775, '−%5 sınırı', 'FontName','Calibri','FontSize',15,'Color',[0.75 0.2 0.15]);
xlim(ax,[0 1]); ylim(ax,[0.455 0.505]); xlabel(ax,'ürün düştükten sonraki süre [s]'); ylabel(ax,'v [m/s]');
legend(ax, {'PI, \tau_{cl} = 0,07 s','PI, \tau_{cl} = 0,05 s','I-P'}, 'Location','southeast','Box','off','FontSize',15);
st(ax); sv(f,'f_ip_boz.png');

f = mk(); ax = axes(f); hold(ax,'on');
plot(ax, t, vref*step(U2,t), 'Color', cIP, 'LineWidth', 2.5);
plot(ax, t, vref*step(PI(1).U,t), 'Color', cPI, 'LineWidth', 2.5);
plot(ax, t, vref*step(PI(2).U,t), 'Color', cP2, 'LineWidth', 2.5);
yline(ax, 12, '--', 'Color', [0.75 0.2 0.15], 'LineWidth', 2); text(ax, 0.55, 12.6, '12 V sınırı', 'FontName','Calibri','FontSize',15,'Color',[0.75 0.2 0.15]);
xlim(ax,[0 0.6]); ylim(ax,[0 15]); xlabel(ax,'t [s]'); ylabel(ax,'u [V]');
legend(ax, {'I-P','PI, \tau_{cl} = 0,07 s','PI, \tau_{cl} = 0,05 s'}, 'Location','east','Box','off','FontSize',15);
st(ax); sv(f,'f_ip_u.png');

%% 5) Simulink senaryolari
mdl = 'konveyor_model'; load_system(mdl);
eps_c = 0.5; qint = 2*pi*r/275; t_urun = 1; assignin('base','TL',TL);
set_vars = @(kz,b,aw,co,en,ma,Tsx,vr) cellfun(@(n,v) assignin('base',n,v), ...
    {'Kp','Ki','b_sp','aw_on','coul_on','enc_on','ma_n','Ts','vref_val'}, {kz(1),kz(2),b,aw,co,en,ma,Tsx,vr});
set_vars([PI(1).Kp PI(1).Ki],1,1,1,0,1,0.01,0.5); o1 = sim(mdl,'StopTime','2');
set_vars([Kp2 Ki2],0,1,1,0,1,0.01,0.5);            o2 = sim(mdl,'StopTime','2');
f = mk(); ax = axes(f); hold(ax,'on');
plot(ax, o1.v_log.Time, o1.v_log.Data, 'Color', cPI, 'LineWidth', 2.5);
plot(ax, o2.v_log.Time, o2.v_log.Data, 'Color', cIP, 'LineWidth', 2.5);
yline(ax, vref, '--', 'Color', cK, 'LineWidth', 1.2); xlim(ax,[0.7 2]); ylim(ax,[0.455 0.51]);
xlabel(ax,'t [s]  (ürün t = 1 s)'); ylabel(ax,'v [m/s]');
legend(ax, {'PI','I-P'}, 'Location','southeast','Box','off','FontSize',15); st(ax); sv(f,'f_sim.png');
f = mk(); ax = axes(f); hold(ax,'on');
stairs(ax, o1.u_log.Time, o1.u_log.Data, 'Color', cPI, 'LineWidth', 2.2);
stairs(ax, o2.u_log.Time, o2.u_log.Data, 'Color', cIP, 'LineWidth', 2.2);
yline(ax, 12, '--', 'Color', [0.75 0.2 0.15], 'LineWidth', 2); xlim(ax,[0 2]); ylim(ax,[0 13]);
xlabel(ax,'t [s]'); ylabel(ax,'u [V]'); legend(ax, {'PI','I-P'}, 'Location','southeast','Box','off','FontSize',15);
st(ax); sv(f,'f_sim_u.png');

% Anti-windup (v* = 0.85 m/s zorlama testi)
PI5 = PI(2);
set_vars([PI5.Kp PI5.Ki],1,1,1,0,1,0.01,0.85); oa = sim(mdl,'StopTime','2');
set_vars([PI5.Kp PI5.Ki],1,0,1,0,1,0.01,0.85); ob = sim(mdl,'StopTime','2');
f = mk(); ax = axes(f); hold(ax,'on');
plot(ax, ob.v_log.Time, ob.v_log.Data, 'Color', [0.75 0.2 0.15], 'LineWidth', 2.5);
plot(ax, oa.v_log.Time, oa.v_log.Data, 'Color', cP2, 'LineWidth', 2.5);
yline(ax, 0.85, '--', 'Color', cK, 'LineWidth', 1.2); xlim(ax,[0 1.0]); ylim(ax,[0 1]);
xlabel(ax,'t [s]'); ylabel(ax,'v [m/s]');
legend(ax, {'anti-windup kapalı','anti-windup açık'}, 'Location','southeast','Box','off','FontSize',15); st(ax); sv(f,'f_aw.png');

% Enkoder: olculen hiz (10 ms, 275 sayim/tur)
set_vars([Kp2 Ki2],0,1,1,1,1,0.01,0.5); oe = sim(mdl,'StopTime','1.2');
f = mk(); ax = axes(f); hold(ax,'on');
stairs(ax, oe.vm_log.Time, oe.vm_log.Data, 'Color', cIP, 'LineWidth', 2);
yline(ax, vref, '--', 'Color', cK, 'LineWidth', 1.2); xlim(ax,[0.6 1]); ylim(ax,[0.47 0.515]);
xlabel(ax,'t [s]'); ylabel(ax,'ölçülen v [m/s]'); st(ax); sv(f,'f_enkoder.png');

%% 6) Urun kutlesi taramasi (veri.json): I-P (R = 8,10,12) ve PI (R = 10)
P0 = struct('N',N,'K',K,'L',L,'Jm',Jm,'bm',bm,'eta',eta,'r',r,'mR',mR,'mB',mB,'bL',bL,'mu',mu,'g',g);
mlist = [0.1 0.2 0.3 0.4 0.5];
veri.kutle = mlist;
for Rx = [8 10 12]
    for tip = 1:2
        d = zeros(size(mlist));
        for i = 1:numel(mlist)
            [Gx, Gdx, TLx] = plant_kur(Rx, mlist(i), P0);
            if tip == 1, C = Kp2 + Ki2/s; else, C = PI(1).Kp + PI(1).Ki/s; end
            Sx = feedback(1, C*Gx);
            d(i) = 100*max(abs(TLx*step(minreal(Gdx*Sx), td)))/vref;
        end
        veri.(sprintf('t%d_R%d', tip, Rx)) = d;
    end
end
veri.PMpi = PMpi; veri.PMip = PMip; veri.Wpi = Wpi; veri.Wip = Wip;
fid = fopen(fullfile(out_dir,'veri.json'),'w'); fwrite(fid, jsonencode(veri)); fclose(fid);
disp(veri);
disp(dir(out_dir));

function [G, Gd, TL] = plant_kur(Rx, mPx, P)
    s  = tf('s');
    JL  = 2*(0.5*P.mR*P.r^2) + (P.mB + mPx)*P.r^2;
    Jeq = P.Jm + JL/P.N^2;  beq = P.bm + P.bL/P.N^2;
    den = (Jeq*s + beq)*(P.L*s + Rx) + P.K^2;
    G   = (P.r/P.N)*P.K/den;  Gd = -(P.r/P.N)*(P.L*s + Rx)/den;
    TL  = P.mu*mPx*P.g*P.r/(P.eta*P.N);
end

function f = themed(f)
    try, theme(f,'light'); catch, end
end
