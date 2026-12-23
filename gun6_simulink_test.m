%% gun6_simulink_test.m  -  konveyor_model.slx senaryolari
% Her senaryo: PI veya I-P, doyma 0-12 V (hep acik), anti-windup, Coulomb, enkoder, Ts
clear; clc; close all;
parametreler;
if ~exist('grafikler','dir'), mkdir grafikler; end
mdl = 'konveyor_model';
eps_c = 0.5;  qint = 2*pi*r/275;  t_urun = 1;      % model degiskenleri (Coulomb yumusatma, enkoder cozunurlugu, urun zamani)
load_system(mdl);

Kdc = (r/N)*K/(R*beq + K^2);  tau = R*Jeq/(R*beq + K^2);
TL  = mu*mP*g*r/(eta*N);
assignin('base','TL',TL);

PI07 = [tau/(Kdc*0.07), tau/(Kdc*0.07)/tau];
PI05 = [tau/(Kdc*0.05), tau/(Kdc*0.05)/tau];
IP   = [(2*25*tau - 1)/Kdc, 625*tau/Kdc];

%        ad                    Kp      Ki      b  aw coul enc ma  Ts    vref
S = {   'PI 0.07  dogrusal',    PI07,   1, 1, 0, 0, 1, 0.01, 0.5
        'I-P      dogrusal',    IP,     0, 1, 0, 0, 1, 0.01, 0.5
        'PI 0.07  doyma+Tc',    PI07,   1, 1, 1, 0, 1, 0.01, 0.5
        'I-P      doyma+Tc',    IP,     0, 1, 1, 0, 1, 0.01, 0.5
        'I-P Ts=20ms doyma+Tc', IP,     0, 1, 1, 0, 1, 0.02, 0.5
        'PI 0.05  AW acik',     PI05,   1, 1, 1, 0, 1, 0.01, 0.5
        'PI 0.05  AW kapali',   PI05,   1, 0, 1, 0, 1, 0.01, 0.5
        'PI 0.05  AW acik  v*=0.85',   PI05, 1, 1, 1, 0, 1, 0.01, 0.85
        'PI 0.05  AW kapali v*=0.85',  PI05, 1, 0, 1, 0, 1, 0.01, 0.85
        'I-P enkoder, MA yok',  IP,     0, 1, 1, 1, 1, 0.01, 0.5
        'I-P enkoder, MA=4',    IP,     0, 1, 1, 1, 4, 0.01, 0.5 };

fprintf('%-30s | %6s %6s %7s %8s %7s %7s\n','Senaryo','asma%','ts[s]','dusus%','toparl','umax','u@urun');
R_ = cell(size(S,1),1);
for k = 1:size(S,1)
    kz = S{k,2};
    assignin('base','Kp',kz(1));  assignin('base','Ki',kz(2));
    assignin('base','b_sp',S{k,3});  assignin('base','aw_on',S{k,4});
    assignin('base','coul_on',S{k,5}); assignin('base','enc_on',S{k,6});
    assignin('base','ma_n',S{k,7});  assignin('base','Ts',S{k,8});
    assignin('base','vref_val',S{k,9});
    out = sim(mdl, 'StopTime','3');
    v = out.v_log.Data;  t = out.v_log.Time;  u = out.u_log.Data;  vr = S{k,9};
    pre = t < 1;  post = t >= 1;
    asma = max(0, (max(v(pre)) - vr)/vr*100);
    i1 = find(abs(v(pre)-vr) > 0.02*vr, 1, 'last');  tsr = t(i1);
    dusus = (vr - min(v(post)))/vr*100;
    tp = t(post);  i2 = find(abs(v(post)-vr) > 0.01*vr, 1, 'last');
    if isempty(i2), toparl = 0; else, toparl = tp(i2) - 1; end
    tu = out.u_log.Time;  umax = max(u(tu < 1));  uurun = max(u(tu >= 1));
    fprintf('%-30s | %6.1f %6.2f %7.1f %8.2f %7.1f %7.1f\n', S{k,1}, asma, tsr, dusus, toparl, umax, uurun);
    R_{k} = struct('t',t,'v',v,'tu',tu,'u',u,'tm',out.vm_log.Time,'vm',out.vm_log.Data);
end

%% Grafikler
figure('Name','Dogrusal ve doymali');
subplot(2,1,1); hold on; for k=[3 4], plot(R_{k}.t, R_{k}.v); end
yline(0.5,'k--'); grid on; xlim([0 2]); legend(S{3,1},S{4,1},'Location','southeast'); ylabel('v [m/s]');
subplot(2,1,2); hold on; for k=[3 4], stairs(R_{k}.tu, R_{k}.u); end
yline(12,'r--'); grid on; xlim([0 2]); ylabel('u [V]'); xlabel('t [s]');
saveas(gcf,'grafikler/g6_pi_ip.png');

figure('Name','Anti-windup');
subplot(2,1,1); hold on; for k=[8 9], plot(R_{k}.t, R_{k}.v); end
yline(0.85,'k--'); grid on; xlim([0 2]); legend(S{8,1},S{9,1}); ylabel('v [m/s]'); title('Anti-windup, v* = 0.85 m/s');
subplot(2,1,2); hold on; for k=[8 9], stairs(R_{k}.tu, R_{k}.u); end
grid on; xlim([0 2]); ylabel('u [V]'); xlabel('t [s]');
saveas(gcf,'grafikler/g6_antiwindup.png');

figure('Name','Enkoder kuantalama');
subplot(2,1,1); hold on; for k=[10 11], stairs(R_{k}.tm, R_{k}.vm); end
grid on; xlim([0.6 1.0]); legend(S{10,1},S{11,1}); ylabel('v olculen [m/s]');
subplot(2,1,2); hold on; for k=[10 11], stairs(R_{k}.tu, R_{k}.u); end
grid on; xlim([0.6 1.0]); ylabel('u [V]'); xlabel('t [s]');
saveas(gcf,'grafikler/g6_enkoder.png');

for k = [10 11]
    w = R_{k}.tu > 0.5 & R_{k}.tu < 0.95;  wv = R_{k}.t > 0.5 & R_{k}.t < 0.95;
    fprintf('%s: 0.5-0.95 s arasi u: std = %.2f V, tepeden tepeye = %.2f V; gercek hiz std = %.4f m/s\n', ...
        S{k,1}, std(R_{k}.u(w)), max(R_{k}.u(w)) - min(R_{k}.u(w)), std(R_{k}.v(wv)));
end
