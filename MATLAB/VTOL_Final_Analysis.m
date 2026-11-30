
%% ============================================================
%  TAIL-SITTER VTOL UAV
%  FINAL ENGINEERING ANALYSIS - UPDATED MASS CASES
%
%  Baseline mass: 3.47 kg
%  Conservative design mass: 3.817 kg
%  Payload assumption: 1 kg included in baseline mass
%
%  NOTE:
%  Preliminary academic design calculations.
%  Not validated for actual flight.
%% ============================================================

clc;
clear;
close all;

fprintf('\n====================================================\n');
fprintf('       TAIL-SITTER VTOL - FINAL ANALYSIS\n');
fprintf('====================================================\n');

%% 1. CONSTANTS

g = 9.81;
rho = 1.225;                   % Air density (kg/m^3)

%% 2. MASS CONFIGURATION

payloadMass = 1.00;            % kg
baselineMass = 3.47;           % kg, provisionally includes payload

growthMargin = 0.10;
designMass = baselineMass * (1 + growthMargin);

baselineWeight = baselineMass * g;
designWeight = designMass * g;

fprintf('\n--- MASS CONFIGURATION ---\n');

fprintf('Payload assumption: %.2f kg\n',payloadMass);
fprintf('Baseline MTOW: %.3f kg\n',baselineMass);
fprintf('Design mass with 10%% margin: %.3f kg\n',designMass);

fprintf('Baseline weight: %.2f N\n',baselineWeight);
fprintf('Design weight: %.2f N\n',designWeight);

%% 3. AIRCRAFT GEOMETRY

wingspan = 1.72;                % m
wingArea = 0.3698;              % m^2
aspectRatio = 8.00;

rootChord = 0.26;               % m
tipChord = 0.17;                % m

fuselageLength = 0.90;          % m
fuselageWidth = 0.10;           % m
fuselageHeight = 0.11;          % m

horizontalTailSpan = 0.55;      % m
horizontalTailChord = 0.12;     % m

verticalFinHeight = 0.22;       % m
verticalFinChord = 0.12;        % m

fprintf('\n--- AIRCRAFT GEOMETRY ---\n');

fprintf('Wingspan: %.2f m\n',wingspan);
fprintf('Wing area: %.4f m^2\n',wingArea);
fprintf('Aspect ratio: %.2f\n',aspectRatio);
fprintf('Root chord: %.2f m\n',rootChord);
fprintf('Tip chord: %.2f m\n',tipChord);
fprintf('Fuselage length: %.2f m\n',fuselageLength);

%% 4. WING LOADING

baselineWingLoading = baselineWeight / wingArea;
designWingLoading = designWeight / wingArea;

fprintf('\n--- WING LOADING ---\n');

fprintf('Baseline wing loading: %.2f N/m^2\n',...
    baselineWingLoading);

fprintf('Design wing loading: %.2f N/m^2\n',...
    designWingLoading);

%% 5. CRUISE PERFORMANCE

cruiseSpeed = 15.00;             % m/s
baselineStallSpeed = 11.19;     % m/s

baselineCL = 0.668;
baselineCD = 0.0472;

baselineDrag = 2.40;             % N

% Assuming unchanged airfoil and configuration,
% approximate CL at the same cruise speed.

designCL = baselineCL * (designMass / baselineMass);

% Approximate stall speed at increased mass.

designStallSpeed = baselineStallSpeed * ...
    sqrt(designMass / baselineMass);

% Simple drag estimate assuming unchanged CD.
designDrag = baselineDrag * ...
    (designMass / baselineMass);

fprintf('\n--- CRUISE PERFORMANCE ---\n');

fprintf('Cruise speed: %.2f m/s\n',cruiseSpeed);

fprintf('\nBASELINE CASE\n');
fprintf('Lift coefficient: %.3f\n',baselineCL);
fprintf('Drag coefficient: %.4f\n',baselineCD);
fprintf('Estimated drag: %.2f N\n',baselineDrag);
fprintf('Stall speed: %.2f m/s\n',baselineStallSpeed);

fprintf('\nDESIGN CASE WITH GROWTH MARGIN\n');
fprintf('Estimated lift coefficient: %.3f\n',designCL);
fprintf('Assumed drag coefficient: %.4f\n',baselineCD);
fprintf('Estimated drag: %.2f N\n',designDrag);
fprintf('Estimated stall speed: %.2f m/s\n',designStallSpeed);

%% 6. PROPULSION CONFIGURATION

numberOfMotors = 4;

totalHoverThrust = baselineWeight;

totalDesignThrust = 61.27;       % N, previous design estimate

baselineHoverThrustPerMotor = ...
    baselineWeight / numberOfMotors;

designHoverThrustPerMotor = ...
    designWeight / numberOfMotors;

availableDesignThrustPerMotor = ...
    totalDesignThrust / numberOfMotors;

baselineTW = totalDesignThrust / baselineWeight;
designTW = totalDesignThrust / designWeight;

fprintf('\n--- PROPULSION ANALYSIS ---\n');

fprintf('Number of motors: %d\n',numberOfMotors);
fprintf('Available total design thrust: %.2f N\n',...
    totalDesignThrust);

fprintf('\nBASELINE CASE\n');
fprintf('Hover thrust per motor: %.2f N\n',...
    baselineHoverThrustPerMotor);
fprintf('Thrust-to-weight ratio: %.2f\n',baselineTW);

fprintf('\nDESIGN CASE WITH GROWTH MARGIN\n');
fprintf('Hover thrust per motor: %.2f N\n',...
    designHoverThrustPerMotor);
fprintf('Required total hover thrust: %.2f N\n',...
    designWeight);
fprintf('Thrust-to-weight ratio: %.2f\n',designTW);

fprintf('Available design thrust per motor: %.2f N\n',...
    availableDesignThrustPerMotor);

if designTW >= 1.5
    fprintf('Preliminary thrust screening: ABOVE 1.5\n');
elseif designTW >= 1.0
    fprintf('Preliminary thrust screening: ABOVE 1.0, BELOW 1.5\n');
else
    fprintf('Preliminary thrust screening: BELOW 1.0\n');
end

%% 7. BATTERY AND POWER ESTIMATES

batteryVoltage = 22.2;           % V
batteryCapacity = 5.0;           % Ah

batteryEnergy = batteryVoltage * batteryCapacity;

referenceHoverPower = 431;       % W
estimatedDesignPower = 1041;    % W

referenceReserve = 19.5;         % Wh

fprintf('\n--- BATTERY ANALYSIS ---\n');

fprintf('Battery configuration: 6S\n');
fprintf('Nominal voltage: %.2f V\n',batteryVoltage);
fprintf('Capacity: %.2f Ah\n',batteryCapacity);
fprintf('Nominal energy: %.2f Wh\n',batteryEnergy);

fprintf('Reference hover power: %.2f W\n',...
    referenceHoverPower);

fprintf('Estimated design power: %.2f W\n',...
    estimatedDesignPower);

fprintf('Reference reserve: %.2f Wh\n',referenceReserve);

% Idealized energy-based duration estimates.
% These are not validated flight endurance predictions.

idealHoverMinutes = ...
    (batteryEnergy / referenceHoverPower) * 60;

idealDesignMinutes = ...
    (batteryEnergy / estimatedDesignPower) * 60;

fprintf('Idealized hover duration: %.2f minutes\n',...
    idealHoverMinutes);

fprintf('Idealized design-power duration: %.2f minutes\n',...
    idealDesignMinutes);

%% 8. MISSION TIME ESTIMATE

takeoffTime = 5;
climbTime = 20;
transitionTime = 10;

cruiseDistance = 5000;           % m
cruiseTime = cruiseDistance / cruiseSpeed;

landingTransitionTime = 20;
landingTime = 5;

totalMissionTime = takeoffTime + climbTime + ...
    transitionTime + cruiseTime + ...
    landingTransitionTime + landingTime;

fprintf('\n--- MISSION ESTIMATE ---\n');

fprintf('Cruise distance: %.2f km\n',cruiseDistance/1000);
fprintf('Cruise speed: %.2f m/s\n',cruiseSpeed);
fprintf('Cruise duration: %.2f seconds\n',cruiseTime);

fprintf('Total mission duration: %.2f seconds\n',...
    totalMissionTime);

fprintf('Total mission duration: %.2f minutes\n',...
    totalMissionTime/60);

%% 9. TRANSITION SIMULATION SUMMARY

initialAltitude = 30.00;          % m
finalAltitude = 38.31;            % m

finalForwardVelocity = 21.19;     % m/s
finalVerticalVelocity = -0.76;   % m/s
finalAirspeed = 21.20;             % m/s

maximumLift = 75.14;              % N
maximumDrag = 6.72;               % N
maximumAoA = 107.80;              % degrees

fprintf('\n--- TRANSITION SIMULATION SUMMARY ---\n');

fprintf('Initial altitude: %.2f m\n',initialAltitude);
fprintf('Final altitude: %.2f m\n',finalAltitude);

fprintf('Altitude change: %.2f m\n',...
    finalAltitude-initialAltitude);

fprintf('Final forward velocity: %.2f m/s\n',...
    finalForwardVelocity);

fprintf('Final vertical velocity: %.2f m/s\n',...
    finalVerticalVelocity);

fprintf('Final airspeed: %.2f m/s\n',finalAirspeed);

fprintf('Maximum lift: %.2f N\n',maximumLift);
fprintf('Maximum drag: %.2f N\n',maximumDrag);

fprintf('Maximum reported AoA: %.2f degrees\n',maximumAoA);

if abs(maximumAoA) > 30
    warning(['Transition AoA is unusually high. ',...
        'Check angle definition and transition model.']);
end

%% 10. GEOMETRIC CLEARANCE SUMMARY

motorWingClearanceFront = 0.057;  % m
motorWingClearanceRear = 0.117;   % m

horizontalTailClearance = 0.300; % m
verticalFinClearance = 0.340;    % m

fuselageClearance = 0.113;       % m
motorHubClearance = 0.266;       % m

fprintf('\n--- GEOMETRIC CLEARANCE ---\n');

fprintf('Front motor-wing clearance: %.3f m\n',...
    motorWingClearanceFront);

fprintf('Rear motor-wing clearance: %.3f m\n',...
    motorWingClearanceRear);

fprintf('Horizontal tail clearance: %.3f m\n',...
    horizontalTailClearance);

fprintf('Vertical fin clearance: %.3f m\n',...
    verticalFinClearance);

fprintf('Fuselage clearance: %.3f m\n',...
    fuselageClearance);

fprintf('Motor hub clearance: %.3f m\n',...
    motorHubClearance);

%% 11. MASS COMPARISON SUMMARY

fprintf('\n====================================================\n');
fprintf('              FINAL MASS COMPARISON\n');
fprintf('====================================================\n');

fprintf('%-30s %12s %12s\n',...
    'PARAMETER','BASELINE','DESIGN');

fprintf('%-30s %12.3f %12.3f\n',...
    'Mass (kg)',baselineMass,designMass);

fprintf('%-30s %12.2f %12.2f\n',...
    'Weight (N)',baselineWeight,designWeight);

fprintf('%-30s %12.2f %12.2f\n',...
    'Wing loading (N/m^2)',...
    baselineWingLoading,designWingLoading);

fprintf('%-30s %12.2f %12.2f\n',...
    'T/W ratio',baselineTW,designTW);

fprintf('%-30s %12.2f %12.2f\n',...
    'Hover thrust/motor (N)',...
    baselineHoverThrustPerMotor,...
    designHoverThrustPerMotor);

fprintf('%-30s %12.2f %12.2f\n',...
    'Stall speed (m/s)',...
    baselineStallSpeed,designStallSpeed);

fprintf('\n====================================================\n');

%% 12. SAVE RESULTS

VTOL_Results.baselineMass = baselineMass;
VTOL_Results.designMass = designMass;

VTOL_Results.payloadMass = payloadMass;

VTOL_Results.baselineWeight = baselineWeight;
VTOL_Results.designWeight = designWeight;

VTOL_Results.baselineWingLoading = baselineWingLoading;
VTOL_Results.designWingLoading = designWingLoading;

VTOL_Results.baselineTW = baselineTW;
VTOL_Results.designTW = designTW;

VTOL_Results.baselineStallSpeed = baselineStallSpeed;
VTOL_Results.designStallSpeed = designStallSpeed;

VTOL_Results.baselineHoverThrustPerMotor = ...
    baselineHoverThrustPerMotor;

VTOL_Results.designHoverThrustPerMotor = ...
    designHoverThrustPerMotor;

VTOL_Results.totalDesignThrust = totalDesignThrust;

VTOL_Results.batteryEnergy = batteryEnergy;
VTOL_Results.idealHoverMinutes = idealHoverMinutes;

VTOL_Results.missionTimeMinutes = totalMissionTime/60;

VTOL_Results.maximumAoA = maximumAoA;

save('VTOL_Final_Results.mat','VTOL_Results');

fprintf('\nResults saved to VTOL_Final_Results.mat\n');

fprintf('\n====================================================\n');
fprintf('       FINAL ANALYSIS COMPLETED\n');
fprintf('====================================================\n');
