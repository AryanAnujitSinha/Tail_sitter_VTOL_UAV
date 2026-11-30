
clc;
clear;
close all;

%% AIRCRAFT PARAMETERS
m = 3.47;
g = 9.81;
rho = 1.225;

W = m*g;
N = 4;

TWR = 1.8;
T_hover = W;
T_design = W*TWR;

T_hover_motor = T_hover/N;
T_design_motor = T_design/N;

%% PROPULSION ASSUMPTIONS
FM = 0.55;          % Propeller figure of merit
eta_motor = 0.85;   % Motor and ESC efficiency
eta_total = FM*eta_motor;

diameters_in = [12 14 16 18];

P_hover = zeros(size(diameters_in));

%% COMPARE PROPELLER DIAMETERS
for i = 1:length(diameters_in)

    D = diameters_in(i)*0.0254;
    A_one = pi*(D/2)^2;
    A_total = N*A_one;

    % Ideal induced hover power
    P_ideal = T_hover^1.5/sqrt(2*rho*A_total);

    % Estimated electrical input power
    P_hover(i) = P_ideal/eta_total;
end

%% SELECT PRELIMINARY REFERENCE DIAMETER
D_selected = 14*0.0254;

A_one = pi*(D_selected/2)^2;
A_total = N*A_one;

P_ideal = T_hover^1.5/sqrt(2*rho*A_total);
P_hover_total = P_ideal/eta_total;

%% DESIGN THRUST POWER ESTIMATE
P_design = P_hover_total*TWR^1.5;
P_design_motor = P_design/N;

%% MISSION ENERGY ESTIMATE
initial_hover = 5;
climb_time = 20;
transition_time = 10;
cruise_time = 328.33;
descent_time = 20;
landing_hover = 5;

vertical_time = initial_hover + climb_time + ...
                descent_time + landing_hover;

P_transition = 1.5*P_hover_total;

P_cruise = 55.50;   % Preliminary cruise estimate
P_avionics = 20;

E_vertical = P_hover_total*vertical_time/3600;
E_transition = P_transition*transition_time/3600;
E_cruise = P_cruise*cruise_time/3600;
E_avionics = P_avionics* ...
    (vertical_time+transition_time+cruise_time)/3600;

E_total = E_vertical + E_transition + ...
          E_cruise + E_avionics;

reserve = 0.30;
E_required = E_total*(1+reserve);

%% BATTERY ESTIMATE
V_battery = 22.2;       % 6S LiPo nominal voltage
capacity_Ah = E_required/V_battery;

% Candidate battery for comparison
candidate_Ah = 5;
candidate_Wh = V_battery*candidate_Ah;
usable_Wh = candidate_Wh*0.80;

%% CURRENT ESTIMATE
I_peak = P_design/V_battery;
I_hover = P_hover_total/V_battery;

%% DISPLAY RESULTS
fprintf('\n===== MOTOR THRUST REQUIREMENTS =====\n');
fprintf('Number of motors: %d\n',N);
fprintf('Total hover thrust: %.2f N\n',T_hover);
fprintf('Hover thrust per motor: %.2f N\n',T_hover_motor);
fprintf('Design thrust per motor: %.2f N\n',T_design_motor);
fprintf('Design thrust per motor: %.2f kgf\n',...
    T_design_motor/g);

fprintf('\n===== PROPELLER COMPARISON =====\n');
for i = 1:length(diameters_in)
    fprintf('%d inch: %.2f W estimated hover power\n',...
        diameters_in(i),P_hover(i));
end

fprintf('\n===== SELECTED 14-INCH REFERENCE =====\n');
fprintf('Total hover electrical power: %.2f W\n',...
    P_hover_total);
fprintf('Hover power per motor: %.2f W\n',...
    P_hover_total/N);
fprintf('Estimated design power: %.2f W\n',P_design);
fprintf('Design power per motor: %.2f W\n',...
    P_design_motor);

fprintf('\n===== BATTERY ENERGY =====\n');
fprintf('Vertical flight energy: %.2f Wh\n',E_vertical);
fprintf('Transition energy: %.2f Wh\n',E_transition);
fprintf('Cruise energy: %.2f Wh\n',E_cruise);
fprintf('Avionics energy: %.2f Wh\n',E_avionics);
fprintf('Estimated mission energy: %.2f Wh\n',E_total);
fprintf('Energy with 30 percent reserve: %.2f Wh\n',...
    E_required);

fprintf('\n===== BATTERY COMPARISON =====\n');
fprintf('Estimated minimum capacity: %.2f Ah\n',capacity_Ah);
fprintf('Candidate battery: 6S %.1f Ah\n',candidate_Ah);
fprintf('Candidate nominal energy: %.2f Wh\n',candidate_Wh);
fprintf('Candidate usable energy (80 percent): %.2f Wh\n',...
    usable_Wh);

fprintf('\n===== ELECTRICAL CURRENT =====\n');
fprintf('Estimated hover current: %.2f A\n',I_hover);
fprintf('Estimated design peak current: %.2f A\n',I_peak);

%% PLOTS
figure;
bar(diameters_in,P_hover);
xlabel('Propeller Diameter (inches)');
ylabel('Estimated Hover Electrical Power (W)');
title('Propeller Diameter vs Hover Power');
grid on;

figure;
energy_values = [E_vertical E_transition E_cruise E_avionics];
bar(energy_values);
set(gca,'XTickLabel',{'Vertical','Transition','Cruise','Avionics'});
ylabel('Energy (Wh)');
title('Estimated Mission Energy Consumption');
grid on;

figure;
bar([P_hover_total P_design]);
set(gca,'XTickLabel',{'Hover Power','Design Power'});
ylabel('Electrical Power (W)');
title('Estimated Propulsion Power');
grid on;
