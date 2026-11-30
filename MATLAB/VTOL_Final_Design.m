
clc;
clear;
close all;

%% =========================================================
%  FINAL TAIL-SITTER VTOL AIRCRAFT DESIGN
%  Four Motor Pusher Configuration
% ==========================================================

fprintf('\n========================================\n');
fprintf('       FINAL VTOL AIRCRAFT DESIGN\n');
fprintf('========================================\n');

%% 1. AIRCRAFT PARAMETERS

% Main wing
b = 1.72;
rootChord = 0.26;
tipChord = 0.17;
wingArea = b*(rootChord+tipChord)/2;
wingThickness = 0.015;

% Fuselage
fuselageLength = 0.90;
fuselageWidth = 0.10;
fuselageHeight = 0.11;

% Horizontal tail
tailSpan = 0.55;
tailChord = 0.12;
tailThickness = 0.012;

% Vertical tail
finHeight = 0.22;
finChord = 0.12;

% Propellers
propDiameter = 0.356;
R = propDiameter/2;

% Centre of gravity (provisional)
CG = [0.065 0 0];

%% 2. MOTOR POSITIONS

motorX = [0.30; 0.30; 0.36; 0.36];
motorY = [-0.34; 0.34; -0.34; 0.34];
motorZ = [0.08; 0.08; -0.08; -0.08];

motorNames = {'M1','M2','M3','M4'};

motorPositions = [motorX motorY motorZ];

%% 3. PRINT AIRCRAFT PARAMETERS

fprintf('\nAIRCRAFT GEOMETRY\n');

fprintf('Wingspan: %.3f m\n',b);
fprintf('Root chord: %.3f m\n',rootChord);
fprintf('Tip chord: %.3f m\n',tipChord);
fprintf('Wing area: %.4f m^2\n',wingArea);

fprintf('Fuselage length: %.3f m\n',fuselageLength);
fprintf('Fuselage width: %.3f m\n',fuselageWidth);
fprintf('Fuselage height: %.3f m\n',fuselageHeight);

fprintf('Horizontal tail span: %.3f m\n',tailSpan);
fprintf('Propeller diameter: %.3f m\n',propDiameter);

%% 4. WING CLEARANCE VALIDATION

halfSpan = b/2;

chordAtY = @(y) rootChord - ...
    (rootChord-tipChord).*abs(y)./halfSpan;

fprintf('\nWING-PROPELLER CLEARANCE\n');

clearance = zeros(4,1);

for i = 1:4

    yMin = max(-halfSpan,motorY(i)-R);
    yMax = min(halfSpan,motorY(i)+R);

    ySamples = linspace(yMin,yMax,1000);

    maxTrailingEdge = max(chordAtY(ySamples));

    clearance(i) = motorX(i)-maxTrailingEdge;

    verticalDistance = abs(motorZ(i));

    if verticalDistance <= R

        lateralRadius = sqrt(R^2-verticalDistance^2);

        yDiskMin = motorY(i)-lateralRadius;
        yDiskMax = motorY(i)+lateralRadius;

        wingOverlap = ...
            yDiskMax >= -halfSpan && ...
            yDiskMin <= halfSpan && ...
            motorX(i) <= maxTrailingEdge && ...
            motorX(i) >= 0;

    else

        wingOverlap = false;

    end

    fprintf('\n%s:\n',motorNames{i});
    fprintf('Motor position: %.3f, %.3f, %.3f m\n',...
        motorX(i),motorY(i),motorZ(i));

    fprintf('Axial clearance: %.3f m\n',clearance(i));

    if wingOverlap
        fprintf('WARNING: Potential wing interference\n');
    else
        fprintf('No wing intersection in simplified model\n');
    end

end

%% 5. PROPELLER SEPARATION CHECK

fprintf('\nPROPELLER SEPARATION\n');

for i = 1:4

    for j = i+1:4

        dx = motorX(i)-motorX(j);
        dy = motorY(i)-motorY(j);
        dz = motorZ(i)-motorZ(j);

        if abs(dx) < 1e-6

            diskDistance = sqrt(dy^2+dz^2);

            if diskDistance < 2*R
                fprintf('%s-%s: Potential disk overlap\n',...
                    motorNames{i},motorNames{j});
            else
                fprintf('%s-%s: No disk overlap\n',...
                    motorNames{i},motorNames{j});
            end

        else

            fprintf('%s-%s: Parallel disk planes, spacing %.3f m\n',...
                motorNames{i},motorNames{j},abs(dx));

        end

    end

end

%% 6. CREATE FINAL AIRCRAFT FIGURE

figure('Name','Final VTOL Aircraft Design',...
       'Color','w',...
       'Position',[100 100 1400 650]);

%% 7. CRUISE CONFIGURATION

ax1 = subplot(1,2,1);

drawAircraft(ax1,0,b,rootChord,tipChord,...
    wingThickness,fuselageLength,...
    fuselageWidth,fuselageHeight,...
    tailSpan,tailChord,tailThickness,...
    finHeight,finChord,...
    motorPositions,motorNames,R,CG);

title(ax1,'HORIZONTAL CRUISE CONFIGURATION',...
    'FontWeight','bold');

%% 8. VERTICAL HOVER CONFIGURATION

ax2 = subplot(1,2,2);

drawAircraft(ax2,-90,b,rootChord,tipChord,...
    wingThickness,fuselageLength,...
    fuselageWidth,fuselageHeight,...
    tailSpan,tailChord,tailThickness,...
    finHeight,finChord,...
    motorPositions,motorNames,R,CG);

title(ax2,'VERTICAL HOVER CONFIGURATION',...
    'FontWeight','bold');

%% 9. SAVE FINAL MODEL

sgtitle('FOUR-MOTOR TAIL-SITTER VTOL UAV',...
    'FontWeight','bold','FontSize',15);

saveas(gcf,'VTOL_Final_Design.png');

savefig(gcf,'VTOL_Final_Design.fig');

fprintf('\n========================================\n');
fprintf('FINAL DESIGN MODEL GENERATED\n');
fprintf('========================================\n');

fprintf('Wing area: %.4f m^2\n',wingArea);
fprintf('Number of motors: 4\n');
fprintf('Propeller diameter: %.3f m\n',propDiameter);
fprintf('Minimum axial wing clearance: %.3f m\n',...
    min(clearance));

fprintf('\nFiles saved:\n');
fprintf('VTOL_Final_Design.png\n');
fprintf('VTOL_Final_Design.fig\n');

fprintf('\nNOTE: Conceptual geometry only.\n');
fprintf('Structural and aerodynamic validation pending.\n');

%% =========================================================
%  LOCAL FUNCTION: DRAW AIRCRAFT
% ==========================================================

function drawAircraft(ax,angleDeg,b,rootChord,tipChord,...
    wingThickness,fuselageLength,fuselageWidth,...
    fuselageHeight,tailSpan,tailChord,tailThickness,...
    finHeight,finChord,motorPositions,motorNames,R,CG)

    hold(ax,'on');

    theta = deg2rad(angleDeg);

    %% MAIN WING

    y = [-b/2 b/2 b/2 -b/2];

    x = [0 0 tipChord rootChord];

    z = wingThickness/2*ones(1,4);

    P = [x' y' z'];

    P = rotateAircraft(P,theta,CG);

    patch(ax,P(:,1),P(:,2),P(:,3),...
        [0.15 0.45 0.80],...
        'FaceAlpha',0.85,...
        'EdgeColor','k');

    z = -wingThickness/2*ones(1,4);

    P = rotateAircraft([x' y' z'],theta,CG);

    patch(ax,P(:,1),P(:,2),P(:,3),...
        [0.15 0.45 0.80],...
        'FaceAlpha',0.85,...
        'EdgeColor','k');

    %% FUSELAGE

    x1 = -0.10;
    x2 = x1+fuselageLength;

    V = [
        x1 -fuselageWidth/2 -fuselageHeight/2
        x2 -fuselageWidth/2 -fuselageHeight/2
        x2  fuselageWidth/2 -fuselageHeight/2
        x1  fuselageWidth/2 -fuselageHeight/2
        x1 -fuselageWidth/2  fuselageHeight/2
        x2 -fuselageWidth/2  fuselageHeight/2
        x2  fuselageWidth/2  fuselageHeight/2
        x1  fuselageWidth/2  fuselageHeight/2
    ];

    F = [
        1 2 3 4
        5 6 7 8
        1 2 6 5
        2 3 7 6
        3 4 8 7
        4 1 5 8
    ];

    V = rotateAircraft(V,theta,CG);

    patch(ax,'Vertices',V,'Faces',F,...
        'FaceColor',[0.75 0.75 0.75],...
        'EdgeColor','k');

    %% HORIZONTAL TAIL

    tailX = 0.66;

    yTail = [-tailSpan/2 tailSpan/2 ...
             tailSpan/2 -tailSpan/2];

    xTail = [tailX tailX tailX+tailChord ...
             tailX+tailChord];

    zTail = tailThickness/2*ones(1,4);

    P = rotateAircraft([xTail' yTail' zTail'],theta,CG);

    patch(ax,P(:,1),P(:,2),P(:,3),...
        [0.85 0.45 0.15],...
        'FaceAlpha',0.9,'EdgeColor','k');

    %% VERTICAL FIN

    finX = [tailX tailX tailX+finChord tailX+finChord];

    finY = -0.006*ones(1,4);

    finZ = [0 finHeight finHeight 0];

    P = rotateAircraft([finX' finY' finZ'],theta,CG);

    patch(ax,P(:,1),P(:,2),P(:,3),...
        [0.85 0.45 0.15],...
        'FaceAlpha',0.9,'EdgeColor','k');

    %% MOTOR ARMS AND PROPELLER DISKS

    t = linspace(0,2*pi,150);

    for i = 1:4

        mx = motorPositions(i,1);
        my = motorPositions(i,2);
        mz = motorPositions(i,3);

        % Motor arm
        arm = [
            0.30 0 mz
            mx my mz
        ];

        arm = rotateAircraft(arm,theta,CG);

        plot3(ax,arm(:,1),arm(:,2),arm(:,3),...
            'k-','LineWidth',3);

        % Propeller disk in YZ plane
        circle = [
            mx*ones(length(t),1),...
            my+R*cos(t)',...
            mz+R*sin(t)'
        ];

        circle = rotateAircraft(circle,theta,CG);

        plot3(ax,circle(:,1),circle(:,2),circle(:,3),...
            'r-','LineWidth',1.8);

        % Motor hub
        hub = rotateAircraft([mx my mz],theta,CG);

        plot3(ax,hub(1),hub(2),hub(3),...
            'ko','MarkerFaceColor','r',...
            'MarkerSize',6);

        % Motor label
        text(ax,hub(1),hub(2),hub(3)+0.04,...
            motorNames{i},'FontWeight','bold');

    end

    %% CENTRE OF GRAVITY

    cgPoint = rotateAircraft(CG,theta,CG);

    plot3(ax,cgPoint(1),cgPoint(2),cgPoint(3),...
        'ko','MarkerFaceColor','y','MarkerSize',8);

    %% GRAPH SETTINGS

    xlabel(ax,'X axis (m)');
    ylabel(ax,'Y axis (m)');
    zlabel(ax,'Z axis (m)');

    grid(ax,'on');
    axis(ax,'equal');
    view(ax,35,25);

    xlim(ax,[-0.8 1.0]);
    ylim(ax,[-1.0 1.0]);
    zlim(ax,[-0.8 1.0]);

    rotate3d(ax,'on');

end

%% =========================================================
%  LOCAL FUNCTION: ROTATE AIRCRAFT ABOUT CG
% ==========================================================

function Pout = rotateAircraft(P,theta,CG)

    Rmat = [
        cos(theta) 0 sin(theta)
        0          1 0
        -sin(theta) 0 cos(theta)
    ];

    Pout = (Rmat*(P-CG)')'+CG;

end
