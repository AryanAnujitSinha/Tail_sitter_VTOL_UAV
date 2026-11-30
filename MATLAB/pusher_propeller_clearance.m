
clc;
clear;
close all;

%% PUSHER PROPELLER GEOMETRY AND CLEARANCE ANALYSIS

fprintf('\n====================================\n');
fprintf(' PUSHER PROPELLER CLEARANCE ANALYSIS\n');
fprintf('====================================\n');

%% WING PARAMETERS

b = 1.72;
halfSpan = b/2;

rootChord = 0.26;
tipChord = 0.17;

propDiameter = 0.356;
R = propDiameter/2;

%% MOTOR POSITIONS

motorX = [0.30; 0.30; 0.36; 0.36];
motorY = [-0.34; 0.34; -0.34; 0.34];
motorZ = [0.08; 0.08; -0.08; -0.08];

motorNames = {'M1','M2','M3','M4'};

%% WING CHORD DISTRIBUTION

% Trapezoidal wing, symmetric about Y=0.
% Leading edge is assumed at X=0.

chordAtY = @(y) rootChord - ...
    (rootChord-tipChord)*abs(y)/halfSpan;

%% CHECK EACH PROPELLER DISK AGAINST WING

n = 1000;
clearance = zeros(4,1);
interference = false(4,1);

fprintf('\nWING AND PROPELLER CHECK\n');

for i = 1:4

    % Propeller disk intersects wing span?
    yMin = max(-halfSpan,motorY(i)-R);
    yMax = min(halfSpan,motorY(i)+R);

    ySamples = linspace(yMin,yMax,n);

    collision = false;

    for j = 1:length(ySamples)

        y = ySamples(j);

        localChord = chordAtY(y);

        % Propeller disk extends to wing plane Z=0?
        verticalDistance = abs(motorZ(i));

        diskAtWingPlane = ...
            verticalDistance <= R && ...
            abs(y-motorY(i)) <= ...
            sqrt(R^2-verticalDistance^2);

        % Is motor disk plane inside local wing chord?
        insideChord = ...
            motorX(i) >= 0 && ...
            motorX(i) <= localChord;

        if diskAtWingPlane && insideChord
            collision = true;
        end

    end

    interference(i) = collision;

    % Axial clearance behind the wing.
    % Conservative: compare against maximum trailing-edge
    % position across the propeller's lateral span.

    maxTrailingEdge = max(chordAtY(ySamples));

    clearance(i) = motorX(i)-maxTrailingEdge;

    fprintf('\n%s:\n',motorNames{i});
    fprintf('Motor position: X=%.3f, Y=%.3f, Z=%.3f m\n',...
        motorX(i),motorY(i),motorZ(i));

    fprintf('Axial clearance from wing envelope: %.3f m\n',...
        clearance(i));

    if collision
        fprintf('RESULT: POTENTIAL WING INTERFERENCE\n');
    else
        fprintf('RESULT: No disk-wing intersection detected\n');
    end

end

%% CHECK PROPELLER-TO-PROPELLER CLEARANCE

fprintf('\n====================================\n');
fprintf(' PROPELLER-TO-PROPELLER CHECK\n');
fprintf('====================================\n');

for i = 1:4

    for j = i+1:4

        dx = motorX(i)-motorX(j);
        dy = motorY(i)-motorY(j);
        dz = motorZ(i)-motorZ(j);

        centerDistance = sqrt(dx^2+dy^2+dz^2);

        % Disk planes are parallel (normal along X).
        % Distinct X planes do not intersect.
        % In the same X plane, compare YZ center distance.

        if abs(dx) < 1e-6

            diskDistance = sqrt(dy^2+dz^2);

            if diskDistance < 2*R
                fprintf('M%d-M%d: POTENTIAL DISK OVERLAP\n',i,j);
            else
                fprintf('M%d-M%d: No disk overlap\n',i,j);
            end

        else

            fprintf('M%d-M%d: Different disk planes; ',i,j);
            fprintf('no ideal geometric disk intersection\n');

        end

    end

end

%% SUMMARY

fprintf('\n====================================\n');
fprintf(' GEOMETRY SUMMARY\n');
fprintf('====================================\n');

fprintf('Wing span: %.2f m\n',b);
fprintf('Root chord: %.2f m\n',rootChord);
fprintf('Tip chord: %.2f m\n',tipChord);
fprintf('Propeller diameter: %.3f m\n',propDiameter);

fprintf('Minimum axial clearance: %.3f m\n',...
    min(clearance));

if any(interference)
    fprintf('\nWARNING: Potential wing interference detected.\n');
else
    fprintf('\nNo wing intersection detected in this model.\n');
end

%% VISUALIZATION

figure('Name','Pusher Motor Geometry');

% Wing surface
[Y,Z] = meshgrid(linspace(-halfSpan,halfSpan,80),...
                 linspace(-0.015,0.015,5));

X = zeros(size(Y));

for k = 1:numel(Y)
    X(k) = chordAtY(Y(k))*0.5;
end

surf(X,Y,Z,'FaceAlpha',0.35,...
    'EdgeColor','none');
hold on;

% Draw wing leading and trailing edges
yWing = linspace(-halfSpan,halfSpan,100);
teWing = chordAtY(yWing);

plot3(zeros(size(yWing)),yWing,zeros(size(yWing)),...
    'k','LineWidth',1.5);

plot3(teWing,yWing,zeros(size(yWing)),...
    'k','LineWidth',1.5);

% Draw propeller disks in YZ planes
angle = linspace(0,2*pi,150);

for i = 1:4

    circleY = motorY(i)+R*cos(angle);
    circleZ = motorZ(i)+R*sin(angle);

    circleX = motorX(i)*ones(size(angle));

    plot3(circleX,circleY,circleZ,...
        'LineWidth',2);

    plot3(motorX(i),motorY(i),motorZ(i),...
        'ro','MarkerFaceColor','r');

    text(motorX(i),motorY(i),motorZ(i)+0.02,...
        motorNames{i},'FontWeight','bold');

end

xlabel('X (m)');
ylabel('Y (m)');
zlabel('Z (m)');

title('Pusher Propeller Placement - Preliminary Geometry');

grid on;
axis equal;
view(35,25);

saveas(gcf,'Pusher_Propeller_Clearance.png');

fprintf('\nGeometry analysis completed.\n');
fprintf('Plot saved as Pusher_Propeller_Clearance.png\n');
