
clc;
clear;
close all;

%% TRANSITION PERFORMANCE ANALYSIS

% Results from the previous simulation
initialAltitude = 30.00;
finalAltitude = 15.92;

finalForwardVelocity = 21.98;
finalTotalVelocity = 22.01;

transitionTime = 10.0;

maximumThrust = 34.32;
maximumDesignThrust = 61.27;

aircraftMass = 3.47;
aircraftWeight = aircraftMass*9.81;

finalLift = 34.03;

targetCruiseSpeed = 15.0;

%% CALCULATIONS

altitudeLoss = initialAltitude-finalAltitude;

altitudeLossPercentage = ...
    (altitudeLoss/initialAltitude)*100;

averageVerticalSpeed = ...
    (finalAltitude-initialAltitude)/transitionTime;

thrustUtilization = ...
    (maximumThrust/maximumDesignThrust)*100;

liftToWeightRatio = finalLift/aircraftWeight;

cruiseSpeedDifference = ...
    finalForwardVelocity-targetCruiseSpeed;

%% RESULTS

fprintf('\n====================================\n');
fprintf(' TRANSITION PERFORMANCE ANALYSIS\n');
fprintf('====================================\n');

fprintf('Altitude loss: %.2f m\n',altitudeLoss);

fprintf('Altitude loss percentage: %.2f %%\n',...
    altitudeLossPercentage);

fprintf('Average vertical velocity: %.2f m/s\n',...
    averageVerticalSpeed);

fprintf('Thrust utilization: %.2f %%\n',...
    thrustUtilization);

fprintf('Final lift-to-weight ratio: %.3f\n',...
    liftToWeightRatio);

fprintf('Cruise speed difference: %.2f m/s\n',...
    cruiseSpeedDifference);

%% BASIC ASSESSMENT

fprintf('\n===== PRELIMINARY ASSESSMENT =====\n');

if altitudeLossPercentage > 20
    fprintf('Altitude loss is significant.\n');
else
    fprintf('Altitude loss is comparatively limited.\n');
end

if liftToWeightRatio >= 1
    fprintf('Final aerodynamic lift reaches aircraft weight.\n');
else
    fprintf('Final aerodynamic lift is below aircraft weight.\n');
end

if maximumThrust < maximumDesignThrust
    fprintf('Calculated thrust is below design thrust target.\n');
else
    fprintf('Calculated thrust reaches or exceeds design target.\n');
end

fprintf('\nAnalysis completed.\n');
