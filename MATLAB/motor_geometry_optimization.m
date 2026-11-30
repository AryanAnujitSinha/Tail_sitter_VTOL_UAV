
clc;
clear;
close all;

%% MOTOR GEOMETRY OPTIMIZATION
% Four-motor tail-sitter UAV
% Preliminary control allocation study

fprintf('\n====================================\n');
fprintf(' MOTOR GEOMETRY OPTIMIZATION\n');
fprintf('====================================\n');

%% AIRCRAFT PARAMETERS

mass = 3.47;
g = 9.81;
weight = mass*g;

Tmax = 15.32;
kQ = 0.015;

% Existing motor positions
motorX = [0.06; 0.06; 0.22; 0.22];
motorY = [-0.34; 0.34; -0.34; 0.34];

% Alternating rotation directions
spin = [1; -1; -1; 1];

%% GEOMETRY CONFIGURATIONS

% Configuration 1: Original geometry
Z1 = [0; 0; 0; 0];

% Configuration 2: Front motors above, rear below
Z2 = [0.05; 0.05; -0.05; -0.05];

% Configuration 3
Z3 = [0.08; 0.08; -0.08; -0.08];

% Configuration 4
Z4 = [0.10; 0.10; -0.10; -0.10];

configurations = {Z1,Z2,Z3,Z4};

configNames = {
    'Original';
    'Offset 0.05 m';
    'Offset 0.08 m';
    'Offset 0.10 m'
};

%% ANALYZE EACH CONFIGURATION

results = zeros(4,5);
allocationMatrices = cell(4,1);

for c = 1:4

    motorZ = configurations{c};

    % Build allocation matrix
    % Outputs:
    % Fx, Mx, My, Mz

    B = zeros(4,4);

    for i = 1:4

        B(1,i) = 1;

        % Rotor reaction torque
        B(2,i) = spin(i)*kQ;

        % Pitch moment about Y
        B(3,i) = motorZ(i);

        % Yaw moment about Z
        B(4,i) = -motorY(i);

    end

    allocationMatrices{c} = B;

    matrixRank = rank(B);
    matrixDet = abs(det(B));

    % Condition number
    if matrixRank == 4
        condNumber = cond(B);
    else
        condNumber = Inf;
    end

    % Maximum theoretical pitch moment using thrust limits
    maxPitchMoment = 2*max(abs(motorZ))*Tmax;
    % Equal-thrust hover
    hoverThrust = weight/4;
    hoverOutput = B*(hoverThrust*ones(4,1));

    results(c,:) = [
        matrixRank,...
        matrixDet,...
        condNumber,...
        maxPitchMoment,...
        hoverOutput(3)
    ];

    fprintf('\n------------------------------------\n');
    fprintf('%s\n',configNames{c});
    fprintf('------------------------------------\n');

    disp('Allocation matrix:');
    disp(B);

    fprintf('Matrix rank: %d / 4\n',matrixRank);
    fprintf('Absolute determinant: %.6f\n',matrixDet);
    fprintf('Condition number: %.4f\n',condNumber);

    fprintf('Maximum theoretical pitch moment: %.4f Nm\n',...
        maxPitchMoment);

    fprintf('Pitch moment during equal-thrust hover: %.4f Nm\n',...
        hoverOutput(3));

end

%% SUMMARY TABLE

fprintf('\n====================================\n');
fprintf(' CONFIGURATION COMPARISON\n');
fprintf('====================================\n');

summaryTable = table( ...
    string(configNames), ...
    results(:,1), ...
    results(:,2), ...
    results(:,3), ...
    results(:,4), ...
    'VariableNames', ...
    {'Configuration','Rank','Determinant', ...
     'ConditionNumber','MaxPitchMoment_Nm'});

disp(summaryTable);

%% PLOT PITCH AUTHORITY

figure('Name','Pitch Control Authority');

bar(results(:,4));

xticks(1:4);
xticklabels(configNames);

ylabel('Maximum theoretical pitch moment (Nm)');
title('Pitch Control Authority Comparison');
grid on;

%% PLOT MOTOR POSITIONS

figure('Name','Motor Geometry Comparison');

for c = 1:4

    subplot(2,2,c);

    motorZ = configurations{c};

    scatter3(motorX,motorY,motorZ,120,'filled');
    hold on;

    for i = 1:4

        text(motorX(i)+0.008,...
             motorY(i),...
             motorZ(i)+0.008,...
             sprintf('M%d',i));

    end

    xlabel('X (m)');
    ylabel('Y (m)');
    zlabel('Z (m)');

    title(configNames{c});
    grid on;
    axis equal;
    view(35,25);

end

%% FINAL ASSESSMENT

fprintf('\n====================================\n');
fprintf(' PRELIMINARY ASSESSMENT\n');
fprintf('====================================\n');

for c = 1:4

    if results(c,1) == 4

        fprintf('%s: Full matrix rank achieved.\n',...
            configNames{c});

    else

        fprintf('%s: Rank deficiency remains.\n',...
            configNames{c});

    end

end

fprintf('\nAircraft weight: %.2f N\n',weight);
fprintf('Maximum total thrust: %.2f N\n',4*Tmax);
fprintf('Theoretical thrust-to-weight ratio: %.2f\n',...
    (4*Tmax)/weight);

fprintf('\nAnalysis completed.\n');

save('motor_geometry_optimization_results.mat',...
    'results','configurations',...
    'allocationMatrices','summaryTable');

%% END
