
clc;
clear;
close all;

%% AIRCRAFT DESIGN INPUTS
m = 3.47;                 % Estimated aircraft mass (kg)
g = 9.81;
W = m*g;

b = 1.72;                 % Wingspan (m)
S = 0.3698;               % Wing area (m^2)
AR = b^2/S;

rho = 1.225;              % Air density (kg/m^3)
V = 15;                   % Cruise velocity (m/s)

CLmax = 1.2;              % Preliminary assumption
CD0 = 0.025;              % Assumed zero-lift drag coefficient
e = 0.80;                 % Assumed Oswald efficiency
eta_prop = 0.65;          % Assumed propeller efficiency

%% PERFORMANCE CALCULATIONS
q = 0.5*rho*V^2;

CL_cruise = W/(q*S);
CD_induced = CL_cruise^2/(pi*e*AR);
CD_total = CD0 + CD_induced;

Drag = q*S*CD_total;
Power_aero = Drag*V;
Power_required = Power_aero/eta_prop;

Stall_speed = sqrt((2*W)/(rho*S*CLmax));

Range_km = 5;
Time_seconds = (Range_km*1000)/V;

%% WING LOADING AND BENDING ESTIMATE
Wing_loading = W/S;

% Approximate root bending moment using elliptical lift distribution
Root_moment = W*b/(3*pi);

%% DISPLAY RESULTS
fprintf('\n===== VTOL AIRCRAFT PERFORMANCE =====\n');
fprintf('Aircraft mass: %.2f kg\n',m);
fprintf('Aircraft weight: %.2f N\n',W);
fprintf('Wing area: %.4f m^2\n',S);
fprintf('Aspect ratio: %.2f\n',AR);
fprintf('Wing loading: %.2f N/m^2\n',Wing_loading);

fprintf('\n===== CRUISE PERFORMANCE =====\n');
fprintf('Cruise speed: %.2f m/s\n',V);
fprintf('Required cruise CL: %.3f\n',CL_cruise);
fprintf('Estimated total CD: %.4f\n',CD_total);
fprintf('Estimated drag: %.2f N\n',Drag);
fprintf('Estimated propulsive power: %.2f W\n',Power_required);

fprintf('\n===== STALL AND MISSION =====\n');
fprintf('Estimated stall speed: %.2f m/s\n',Stall_speed);
fprintf('Estimated stall speed: %.2f km/h\n',Stall_speed*3.6);
fprintf('Time to cover 5 km at cruise speed: %.2f minutes\n',...
    Time_seconds/60);

fprintf('\n===== STRUCTURAL ESTIMATE =====\n');
fprintf('Approximate wing root bending moment: %.2f Nm\n',...
    Root_moment);

%% PLOTS
figure;
bar([V Stall_speed]);
set(gca,'XTickLabel',{'Cruise Speed','Stall Speed'});
ylabel('Velocity (m/s)');
title('Aircraft Speed Performance');
grid on;

figure;
bar([CD0 CD_induced CD_total]);
set(gca,'XTickLabel',{'Zero-lift Drag','Induced Drag','Total Drag'});
ylabel('Drag Coefficient');
title('Estimated Drag Breakdown');
grid on;

figure;
bar([Drag Power_required]);
set(gca,'XTickLabel',{'Drag (N)','Power (W)'});
title('Cruise Drag and Power Estimate');
grid on;
