
clc;
clear;
close all;

%% TAIL-SITTER VTOL - AIRCRAFT PRELIMINARY SIZING

% 1. AIRCRAFT MASS BUDGET (kg)

payload = 1.000;
wing = 0.450;
fuselage_tail = 0.350;
motors = 0.400;
propellers = 0.100;
ESCs = 0.120;
battery = 0.700;
flight_controller = 0.100;
wiring = 0.100;
landing_structure = 0.150;

mass_components = [payload wing fuselage_tail ...
    motors propellers ESCs battery ...
    flight_controller wiring landing_structure];

MTOW = sum(mass_components);

% 2. DESIGN PARAMETERS

g = 9.81;
rho = 1.225;

b = 1.72;       % Wingspan (m)
Cr = 0.26;      % Root chord (m)
Ct = 0.17;      % Tip chord (m)

S = b*(Cr+Ct)/2;
AR = b^2/S;

% 3. AIRCRAFT WEIGHT

W = MTOW*g;

% 4. WING LOADING

wing_loading = W/S;
mass_wing_loading = MTOW/S;

% 5. STALL SPEED

CLmax = 1.2;   % Assumed, to be validated

Vs = sqrt((2*W)/(rho*S*CLmax));

% 6. CRUISE SPEED

cruise_speed = 15;

cruise_ratio = cruise_speed/Vs;

% 7. THRUST REQUIREMENT

TW = 1.8;

total_thrust_N = TW*W;
total_thrust_kgf = total_thrust_N/g;

% 8. DESIGN MASS WITH 10% GROWTH MARGIN

growth_margin = 0.10;
design_mass = MTOW*(1+growth_margin);

%% DISPLAY RESULTS

fprintf('\n===== VTOL AIRCRAFT SIZING =====\n');

fprintf('\nMASS ANALYSIS\n');
fprintf('Payload: %.2f kg\n',payload);
fprintf('Estimated MTOW: %.2f kg\n',MTOW);
fprintf('Mass with 10%% margin: %.2f kg\n',design_mass);

fprintf('\nWING ANALYSIS\n');
fprintf('Wing area: %.4f m^2\n',S);
fprintf('Aspect ratio: %.2f\n',AR);
fprintf('Wing loading: %.2f N/m^2\n',wing_loading);
fprintf('Mass wing loading: %.2f kg/m^2\n', ...
    mass_wing_loading);

fprintf('\nAERODYNAMIC ANALYSIS\n');
fprintf('Assumed CLmax: %.2f\n',CLmax);
fprintf('Estimated stall speed: %.2f m/s\n',Vs);
fprintf('Stall speed: %.2f km/h\n',Vs*3.6);
fprintf('Cruise speed: %.2f m/s\n',cruise_speed);
fprintf('Cruise/stall ratio: %.2f\n',cruise_ratio);

fprintf('\nPROPULSION ANALYSIS\n');
fprintf('Thrust-to-weight ratio: %.2f\n',TW);
fprintf('Total thrust required: %.2f N\n',total_thrust_N);
fprintf('Total static thrust: %.2f kgf\n',total_thrust_kgf);

%% MASS BREAKDOWN GRAPH

figure;

pie(mass_components);
legend('Payload','Wing','Fuselage and tail', ...
    'Motors','Propellers','ESCs','Battery', ...
    'Flight controller','Wiring','Landing structure', ...
    'Location','eastoutside');

title('VTOL Aircraft Preliminary Mass Distribution');

%% DISPLAY DESIGN SUMMARY

fprintf('\n===== END OF PRELIMINARY SIZING =====\n');
