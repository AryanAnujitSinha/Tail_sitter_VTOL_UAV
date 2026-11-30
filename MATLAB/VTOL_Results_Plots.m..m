
%% TAIL-SITTER VTOL UAV - FINAL RESULTS AND PLOTS
% Preliminary design results for academic simulation project
% Values are based on previous MATLAB calculations.
% These plots are not flight-test or certification evidence.

clc;
close all;

%% 1. AIRCRAFT PARAMETERS

mass = 3.47;                 % kg (provisional)
g = 9.81;
weight = mass*g;

wingspan = 1.72;              % m
wingArea = 0.3698;            % m^2
aspectRatio = 8.0;
rootChord = 0.26;             % m
tipChord = 0.17;              % m
fuselageLength = 0.90;        % m

cruiseSpeed = 15;             % m/s
stallSpeed = 11.19;           % m/s
CL = 0.668;
CD = 0.0472;
drag = 2.40;                  % N

%% 2. PROPULSION PARAMETERS

numberOfMotors = 4;
hoverThrust = 8.51;           % N per motor
designThrust = 15.32;         % N per motor
totalDesignThrust = 61.27;    % N
thrustWeightRatio = 1.80;

propellerDiameter = 0.356;    % m

%% 3. BATTERY PARAMETERS

batteryVoltage = 22.2;        % V
batteryCapacity = 5;          % Ah
batteryEnergy = 111;          % Wh
referenceHoverPower = 431;    % W
estimatedDesignPower = 1041; % W
referenceReserve = 19.5;      % Wh

%% 4. MISSION PARAMETERS

takeoffTime = 5;
climbTime = 20;
transitionTime = 10;
cruiseTime = 5000/cruiseSpeed;
landingTransitionTime = 20;
landingTime = 5;

phaseNames = {
    'Takeoff'
    'Climb'
    'Transition'
    'Cruise'
    'Landing transition'
    'Landing'
};

phaseTimes = [
    takeoffTime
    climbTime
    transitionTime
    cruiseTime
    landingTransitionTime
    landingTime
];

totalMissionTime = sum(phaseTimes);

%% 5. CLEARANCE PARAMETERS

clearanceNames = {
    'Motor-wing M1/M2'
    'Motor-wing M3/M4'
    'Horizontal tail'
    'Vertical fin'
    'Fuselage'
    'Motor hub'
};

clearanceValues = [
    0.057
    0.117
    0.300
    0.340
    0.113
    0.266
];

%% 6. TRANSITION SIMULATION SUMMARY

initialAltitude = 30;
finalAltitude = 38.31;
finalForwardVelocity = 21.19;
finalVerticalVelocity = -0.76;
finalAirspeed = 21.20;
maximumLift = 75.14;
maximumDrag = 6.72;
maximumAoA = 107.80;

%% 7. CREATE OUTPUT FOLDER

outputFolder = 'VTOL_Final_Plots';

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

%% FIGURE 1: AIRCRAFT GEOMETRY

figure('Name','Aircraft Geometry','Color','w');

plot([-wingspan/2 wingspan/2],[0 0], ...
    'LineWidth',5);
hold on;

plot([-rootChord/2 rootChord/2],[-0.05 -0.05], ...
    'LineWidth',3);

plot([0 0],[-fuselageLength/2 fuselageLength/2], ...
    'LineWidth',4);

grid on;
axis equal;

xlabel('Lateral position (m)');
ylabel('Longitudinal position (m)');
title('Tail-Sitter VTOL - Conceptual Geometry');

text(0,0.06,sprintf('Wingspan = %.2f m',wingspan), ...
    'HorizontalAlignment','center');

exportgraphics(gcf,fullfile(outputFolder,...
    '01_Aircraft_Geometry.png'));

%% FIGURE 2: CRUISE PERFORMANCE

figure('Name','Cruise Performance','Color','w');

performanceValues = [cruiseSpeed stallSpeed drag];

bar(performanceValues);

set(gca,'XTickLabel', ...
    {'Cruise speed (m/s)','Stall speed (m/s)','Drag (N)'});

ylabel('Numerical value');
title('Cruise Performance Parameters');
grid on;

exportgraphics(gcf,fullfile(outputFolder,...
    '02_Cruise_Performance.png'));

%% FIGURE 3: THRUST DISTRIBUTION

figure('Name','Motor Thrust','Color','w');

motorNames = {'M1','M2','M3','M4'};

hoverValues = repmat(hoverThrust,1,4);
designValues = repmat(designThrust,1,4);

bar([hoverValues(:),designValues(:)]);

set(gca,'XTickLabel',motorNames);
xlabel('Motor');
ylabel('Thrust per motor (N)');

legend('Hover thrust','Design thrust','Location','northwest');
title('Four-Motor Thrust Distribution');
grid on;

exportgraphics(gcf,fullfile(outputFolder,...
    '03_Motor_Thrust.png'));

%% FIGURE 4: THRUST-TO-WEIGHT RATIO

figure('Name','Thrust Weight Ratio','Color','w');

bar(thrustWeightRatio);

hold on;
yline(1,'--r','T/W = 1');

ylabel('Thrust-to-weight ratio');
title('Aircraft Thrust-to-Weight Ratio');
grid on;

exportgraphics(gcf,fullfile(outputFolder,...
    '04_Thrust_Weight_Ratio.png'));

%% FIGURE 5: MISSION PHASE DURATION

figure('Name','Mission Timeline','Color','w');

bar(phaseTimes);

set(gca,'XTickLabel',phaseNames);
xtickangle(25);

ylabel('Duration (seconds)');
title(sprintf('Mission Timeline - Total %.2f minutes',...
    totalMissionTime/60));

grid on;

exportgraphics(gcf,fullfile(outputFolder,...
    '05_Mission_Timeline.png'));

%% FIGURE 6: TRANSITION PERFORMANCE SUMMARY

figure('Name','Transition Summary','Color','w');

subplot(2,2,1);
bar([initialAltitude finalAltitude]);
set(gca,'XTickLabel',{'Initial','Final'});
ylabel('Altitude (m)');
title('Altitude');

subplot(2,2,2);
bar([finalForwardVelocity finalVerticalVelocity]);
set(gca,'XTickLabel',{'Forward','Vertical'});
ylabel('Velocity (m/s)');
title('Final Velocity Components');

subplot(2,2,3);
bar([maximumLift maximumDrag]);
set(gca,'XTickLabel',{'Maximum lift','Maximum drag'});
ylabel('Force (N)');
title('Maximum Aerodynamic Forces');

subplot(2,2,4);
bar(maximumAoA);
ylabel('Angle (degrees)');
title('Maximum Reported Angle of Attack');

sgtitle('Transition Simulation - Reported Summary');

exportgraphics(gcf,fullfile(outputFolder,...
    '06_Transition_Summary.png'));

%% FIGURE 7: GEOMETRIC CLEARANCE

figure('Name','Clearance Analysis','Color','w');

bar(clearanceValues);

set(gca,'XTickLabel',clearanceNames);
xtickangle(25);

ylabel('Clearance (m)');
title('Preliminary Geometric Clearance Analysis');
grid on;

exportgraphics(gcf,fullfile(outputFolder,...
    '07_Clearance_Analysis.png'));

%% FIGURE 8: BATTERY ENERGY AND POWER ESTIMATES

figure('Name','Battery Analysis','Color','w');

subplot(1,2,1);
bar([batteryEnergy referenceReserve]);
set(gca,'XTickLabel',{'Nominal energy','Reference reserve'});
ylabel('Energy (Wh)');
title('Battery Energy');

subplot(1,2,2);
bar([referenceHoverPower estimatedDesignPower]);
set(gca,'XTickLabel',{'Reference hover','Estimated design'});
ylabel('Power (W)');
title('Power Estimates');

sgtitle('Preliminary Battery and Power Analysis');

exportgraphics(gcf,fullfile(outputFolder,...
    '08_Battery_Analysis.png'));

%% 9. SAVE NUMERICAL SUMMARY

save(fullfile(outputFolder,'VTOL_Plot_Data.mat'));

fprintf('\n========================================\n');
fprintf(' VTOL RESULTS PLOTTING COMPLETED\n');
fprintf('========================================\n');

fprintf('Aircraft mass: %.2f kg (provisional)\n',mass);
fprintf('Aircraft weight: %.2f N\n',weight);
fprintf('Cruise speed: %.2f m/s\n',cruiseSpeed);
fprintf('Total design thrust: %.2f N\n',totalDesignThrust);
fprintf('Thrust-to-weight ratio: %.2f\n',thrustWeightRatio);
fprintf('Corrected mission estimate: %.2f minutes\n',...
    totalMissionTime/60);

fprintf('\n8 figures saved in: %s\n',outputFolder);
fprintf('========================================\n');
