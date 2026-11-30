clc;
clear;
close all;

%% FOUR-MOTOR TAIL-SITTER CONTROL ALLOCATION

% Motor positions in aircraft body coordinates
% X = longitudinal axis
% Y = wingspan axis
% Z = vertical axis

motorX = [0.06; 0.06; 0.22; 0.22];
motorY = [-0.34; 0.34; -0.34; 0.34];
motorZ = [0; 0; 0; 0];

% Motor rotation directions
% +1 = CW, -1 = CCW (sign convention for this model)
spin = [1; -1; -1; 1];

% Aircraft parameters
mass = 3.47;
g = 9.81;
weight = mass*g;

% Preliminary thrust-to-reaction-torque ratio
% This is an illustrative assumption, NOT measured motor data.
kQ = 0.015;   % m

% Maximum design thrust per motor
Tmax = 15.32; % N

%% BUILD CONTROL ALLOCATION MATRIX

% Output vector:
% [Total X thrust;
%  Roll moment about X;
%  Pitch moment about Y;
%  Yaw moment about Z]

B = zeros(4,4);

for i = 1:4

    B(1,i) = 1;

    % Rotor reaction torque about X
    B(2,i) = spin(i)*kQ;

    % Thrust moment about Y
    B(3,i) = motorZ(i);

    % Thrust moment about Z
    B(4,i) = -motorY(i);

end

%% DISPLAY MOTOR CONFIGURATION

fprintf('\n====================================\n');
fprintf(' FOUR-MOTOR CONTROL ALLOCATION\n');
fprintf('====================================\n');

for i = 1:4
    fprintf('M%d: X=%.2f, Y=%.2f, Z=%.2f m | %s\n', ...
        i,motorX(i),motorY(i),motorZ(i), ...
        rotationName(spin(i)));
end

fprintf('\nAircraft mass: %.2f kg\n',mass);
fprintf('Aircraft weight: %.2f N\n',weight);
fprintf('Maximum thrust per motor: %.2f N\n',Tmax);

%% DISPLAY ALLOCATION MATRIX

disp(' ');
disp('Control allocation matrix B:');
disp(B);

fprintf('\nMatrix rank: %d out of 4\n',rank(B));

fprintf('\nAvailable independent control outputs:\n');

if rank(B) < 4
    fprintf('The four requested outputs are NOT independently controllable.\n');
else
    fprintf('All four outputs are independently controllable.\n');
end

%% HOVER THRUST TEST

hoverThrust = weight/4;
motorThrust = ones(4,1)*hoverThrust;

hoverOutput = B*motorThrust;

fprintf('\n====================================\n');
fprintf(' EQUAL-THRUST HOVER TEST\n');
fprintf('====================================\n');

fprintf('Required thrust per motor: %.2f N\n',hoverThrust);
fprintf('Total thrust: %.2f N\n',hoverOutput(1));
fprintf('Roll moment: %.4f Nm\n',hoverOutput(2));
fprintf('Pitch moment: %.4f Nm\n',hoverOutput(3));
fprintf('Yaw moment: %.4f Nm\n',hoverOutput(4));

%% PITCH AUTHORITY CHECK

fprintf('\n====================================\n');
fprintf(' PITCH CONTROL AUTHORITY CHECK\n');
fprintf('====================================\n');

if all(motorZ == 0)
    fprintf('WARNING: All motor thrust lines lie at Z = 0.\n');
    fprintf('Differential thrust cannot generate pitch moment about Y.\n');
else
    fprintf('Motor Z offsets provide a possible pitch moment.\n');
end

%% MOTOR THRUST LIMIT CHECK

fprintf('\n====================================\n');
fprintf(' MOTOR THRUST CAPACITY\n');
fprintf('====================================\n');

totalMaximumThrust = 4*Tmax;

fprintf('Total maximum design thrust: %.2f N\n', ...
    totalMaximumThrust);

fprintf('Aircraft weight: %.2f N\n',weight);

fprintf('Available thrust-to-weight ratio: %.2f\n', ...
    totalMaximumThrust/weight);

%% PLOT MOTOR LOCATIONS

figure('Name','Motor Configuration');

scatter(motorX,motorY,120,'filled');
hold on;

for i = 1:4
    text(motorX(i)+0.008,motorY(i), ...
        sprintf('M%d (%s)',i,rotationName(spin(i))));
end

xlabel('X Position (m)');
ylabel('Y Position (m)');
title('Four-Motor Tail-Sitter Layout');
grid on;
axis equal;

%% PLOT CONTROL ALLOCATION MATRIX

figure('Name','Control Allocation Matrix');

imagesc(B);
colorbar;

xlabel('Motor Number');
ylabel('Control Output');
title('Motor Control Allocation Matrix');

yticks(1:4);
yticklabels({'Total Thrust X','Roll X','Pitch Y','Yaw Z'});
xticks(1:4);
xticklabels({'M1','M2','M3','M4'});

%% SAVE RESULTS

save('motor_control_results.mat', ...
    'B','motorX','motorY','motorZ','spin', ...
    'hoverOutput','hoverThrust','Tmax','kQ');

fprintf('\nControl allocation analysis completed.\n');
fprintf('Results saved to motor_control_results.mat\n');

%% LOCAL FUNCTION

function name = rotationName(direction)

    if direction == 1
        name = 'CW';
    else
        name = 'CCW';
    end

end