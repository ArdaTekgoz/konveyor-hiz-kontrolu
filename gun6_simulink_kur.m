%% gun6_simulink_kur.m  -  konveyor_model.slx dosyasini komut satirindan uretir
% Tek denetleyici yapisi: u = I + Kp*(b*v* - v),  I = integral(Ki*e)
%   b = 1 -> PI,   b = 0 -> I-P
% Anti-windup: kenetleme (clamping), toplam u uzerinden
clear; clc; bdclose all;
parametreler;                           % N, R, K, L, Jm, bm, ... Ts, vref, Tc

mdl = 'konveyor_model';
if exist([mdl '.slx'],'file'), delete([mdl '.slx']); end
new_system(mdl);
set_param(mdl, 'Solver','ode4', 'FixedStep','1e-4', 'StopTime','3');

%% Calisma alani degiskenleri (varsayilan: I-P, dogrusal olmayan etkiler acik)
s_ = tf('s');
Kdc_ = (r/N)*K/(R*beq + K^2);  tau_ = R*Jeq/(R*beq + K^2);
Kp = (2*25*tau_ - 1)/Kdc_;   Ki = 625*tau_/Kdc_;
b_sp = 0;  aw_on = 1;  coul_on = 1;  enc_on = 0;  ma_n = 1;
TL = mu*mP*g*r/(eta*N);   t_urun = 1;
eps_c = 0.5;                            % Coulomb isaret yumusatma [rad/s]
qint  = 2*pi*r/275;                     % enkoder cozunurlugu [m / sayim]
vref_val = vref;

%% ---- Referans ----
ekle(mdl,'ref','simulink/Sources/Step', 30,150, 'Time','0','Before','0','After','vref_val','SampleTime','Ts');

%% ---- Kontrolcu (ayrik, Ts) ----
ekle(mdl,'g_b','simulink/Math Operations/Gain', 120,60, 'Gain','b_sp');
ekle(mdl,'e_sum','simulink/Math Operations/Sum', 200,150, 'Inputs','+-');
ekle(mdl,'pe_sum','simulink/Math Operations/Sum', 200,60, 'Inputs','+-');
ekle(mdl,'g_Kp','simulink/Math Operations/Gain', 290,60, 'Gain','Kp');
ekle(mdl,'g_Ki','simulink/Math Operations/Gain', 290,150, 'Gain','Ki');
ekle(mdl,'prod_aw','simulink/Math Operations/Product', 380,150);
ekle(mdl,'integ_I','simulink/Discrete/Discrete-Time Integrator', 470,150, 'IntegratorMethod','Forward Euler','SampleTime','Ts','InitialCondition','0');
ekle(mdl,'u_sum','simulink/Math Operations/Sum', 560,100, 'Inputs','++');
ekle(mdl,'sat_u','simulink/Discontinuities/Saturation', 650,100, 'UpperLimit','12','LowerLimit','0');
ekle(mdl,'d_sat','simulink/Math Operations/Sum', 650,200, 'Inputs','+-');
ekle(mdl,'prod_c','simulink/Math Operations/Product', 380,260);
ekle(mdl,'cmp','simulink/Logic and Bit Operations/Compare To Zero', 470,260, 'relop','>');
ekle(mdl,'to_dbl','simulink/Signal Attributes/Data Type Conversion', 560,260, 'OutDataTypeStr','double');
ekle(mdl,'g_aw','simulink/Math Operations/Gain', 650,260, 'Gain','aw_on');
ekle(mdl,'bir','simulink/Sources/Constant', 560,330, 'Value','1','SampleTime','Ts');
ekle(mdl,'birmin','simulink/Math Operations/Sum', 740,300, 'Inputs','+-');

%% ---- Motor ve konveyor (surekli) ----
ekle(mdl,'sum_el','simulink/Math Operations/Sum', 800,100, 'Inputs','+-');
ekle(mdl,'tf_el','simulink/Continuous/Transfer Fcn', 880,100, 'Numerator','1','Denominator','[L R]');
ekle(mdl,'g_Kt','simulink/Math Operations/Gain', 970,100, 'Gain','K');
ekle(mdl,'urun','simulink/Sources/Step', 970,170, 'Time','t_urun','Before','0','After','TL');
ekle(mdl,'sum_m','simulink/Math Operations/Sum', 1060,110, 'Inputs','+---');
ekle(mdl,'g_J','simulink/Math Operations/Gain', 1150,110, 'Gain','1/Jeq');
ekle(mdl,'integ_w','simulink/Continuous/Integrator', 1240,110, 'InitialCondition','0');
ekle(mdl,'g_emf','simulink/Math Operations/Gain', 1000,250, 'Gain','K');
ekle(mdl,'g_vis','simulink/Math Operations/Gain', 1000,310, 'Gain','beq');
ekle(mdl,'g_eps','simulink/Math Operations/Gain', 900,370, 'Gain','1/eps_c');
ekle(mdl,'sat_c','simulink/Discontinuities/Saturation', 980,370, 'UpperLimit','1','LowerLimit','-1');
ekle(mdl,'g_Tc','simulink/Math Operations/Gain', 1060,370, 'Gain','Tc*coul_on');
ekle(mdl,'g_v','simulink/Math Operations/Gain', 1330,110, 'Gain','r/N');

%% ---- Sensor: enkoder (kuantalama), hiz turevi, hareketli ortalama ----
ekle(mdl,'integ_x','simulink/Continuous/Integrator', 1330,200, 'InitialCondition','0');
ekle(mdl,'zoh_x','simulink/Discrete/Zero-Order Hold', 1420,200, 'SampleTime','Ts');
ekle(mdl,'quant','simulink/Discontinuities/Quantizer', 1510,200, 'QuantizationInterval','qint');
ekle(mdl,'dder','simulink/Discrete/Discrete Derivative', 1600,200, 'ICPrevScaledInput','0');
ekle(mdl,'zoh_v','simulink/Discrete/Zero-Order Hold', 1420,290, 'SampleTime','Ts');
ekle(mdl,'enc_c','simulink/Sources/Constant', 1510,245, 'Value','enc_on');
ekle(mdl,'sw','simulink/Signal Routing/Switch', 1700,240, 'Criteria','u2 >= Threshold','Threshold','0.5');
ekle(mdl,'fir','simulink/Discrete/Discrete FIR Filter', 1790,240, 'Coefficients','ones(1,ma_n)/ma_n');

%% ---- Kayit ----
for ad = {'v_log','u_log','vm_log'}
    ekle(mdl, ad{1}, 'simulink/Sinks/To Workspace', 1900, 100+40*find(strcmp({'v_log','u_log','vm_log'},ad{1})), ...
        'VariableName',ad{1},'SaveFormat','Timeseries');
end

%% ---- Baglantilar: kontrolcu ----
bagla(mdl,'ref/1','g_b/1');           bagla(mdl,'ref/1','e_sum/1');
bagla(mdl,'g_b/1','pe_sum/1');
bagla(mdl,'fir/1','e_sum/2');         bagla(mdl,'fir/1','pe_sum/2');
bagla(mdl,'pe_sum/1','g_Kp/1');
bagla(mdl,'e_sum/1','g_Ki/1');
bagla(mdl,'g_Ki/1','prod_aw/1');      bagla(mdl,'birmin/1','prod_aw/2');
bagla(mdl,'prod_aw/1','integ_I/1');
bagla(mdl,'integ_I/1','u_sum/1');     bagla(mdl,'g_Kp/1','u_sum/2');
bagla(mdl,'u_sum/1','sat_u/1');
bagla(mdl,'u_sum/1','d_sat/1');       bagla(mdl,'sat_u/1','d_sat/2');
bagla(mdl,'d_sat/1','prod_c/1');      bagla(mdl,'e_sum/1','prod_c/2');
bagla(mdl,'prod_c/1','cmp/1');        bagla(mdl,'cmp/1','to_dbl/1');
bagla(mdl,'to_dbl/1','g_aw/1');
bagla(mdl,'bir/1','birmin/1');        bagla(mdl,'g_aw/1','birmin/2');

%% ---- Baglantilar: motor ----
bagla(mdl,'sat_u/1','sum_el/1');
bagla(mdl,'g_emf/1','sum_el/2');
bagla(mdl,'sum_el/1','tf_el/1');      bagla(mdl,'tf_el/1','g_Kt/1');
bagla(mdl,'g_Kt/1','sum_m/1');        bagla(mdl,'urun/1','sum_m/2');
bagla(mdl,'g_vis/1','sum_m/3');       bagla(mdl,'g_Tc/1','sum_m/4');
bagla(mdl,'sum_m/1','g_J/1');         bagla(mdl,'g_J/1','integ_w/1');
bagla(mdl,'integ_w/1','g_emf/1');     bagla(mdl,'integ_w/1','g_vis/1');
bagla(mdl,'integ_w/1','g_eps/1');     bagla(mdl,'g_eps/1','sat_c/1');
bagla(mdl,'sat_c/1','g_Tc/1');
bagla(mdl,'integ_w/1','g_v/1');

%% ---- Baglantilar: sensor ve kayit ----
bagla(mdl,'g_v/1','integ_x/1');       bagla(mdl,'integ_x/1','zoh_x/1');
bagla(mdl,'zoh_x/1','quant/1');       bagla(mdl,'quant/1','dder/1');
bagla(mdl,'g_v/1','zoh_v/1');
bagla(mdl,'dder/1','sw/1');           bagla(mdl,'enc_c/1','sw/2');
bagla(mdl,'zoh_v/1','sw/3');
bagla(mdl,'sw/1','fir/1');
bagla(mdl,'g_v/1','v_log/1');
bagla(mdl,'sat_u/1','u_log/1');
bagla(mdl,'fir/1','vm_log/1');

save_system(mdl, fullfile(pwd, [mdl '.slx']));
fprintf('Model uretildi: %s\n', fullfile(pwd, [mdl '.slx']));

%% Derleme kontrolu (cebirsel dongu, bagli olmayan port vb.)
try
    set_param(mdl,'SimulationCommand','update');
    disp('update: tamam (cebirsel dongu / baglanti hatasi yok)');
catch e
    disp(['update hatasi: ' e.message]);
end

%% ---------- yerel fonksiyonlar ----------
function ekle(mdl, ad, kutu, x, y, varargin)
    add_block(kutu, [mdl '/' ad], 'Position', [x y x+55 y+30], varargin{:});
end

function bagla(mdl, a, b)
    add_line(mdl, a, b, 'autorouting','on');
end
