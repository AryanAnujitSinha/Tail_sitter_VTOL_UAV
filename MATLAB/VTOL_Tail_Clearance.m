
clc;
clear;
close all;

%% =========================================================
%  VTOL TAIL CLEARANCE AND INTERFERENCE ANALYSIS
%  Four-Motor Tail-Sitter UAV
% ==========================================================

fprintf('\n========================================\n');
fprintf('   VTOL TAIL CLEARANCE ANALYSIS\n');
fprintf('========================================\n');

%% 1. AIRCRAFT PARAMETERS

b = 1.72;

rootChord = 0.26;
tipChord = 0.17;

propDiameter = 0.356;
R = propDiameter/2;

fuselageLength = 0.90;
fuselageWidth = 0.10;
fuselageHeight = 0.11;

tailSpan = 0.55;
tailChord = 0.12;
tailThickness = 0.012;

finHeight = 0.22;
finChord = 0.12;
finThickness = 0.012;

hubRadius = 0.025;

%% 2. MOTOR POSITIONS

motorPositions = [
    0.30 -0.34  0.08
    0.30  0.34  0.08
    0.36 -0.34 -0.08
    0.36  0.34 -0.08
];

motorNames = {'M1','M2','M3','M4'};

%% 3. AIRCRAFT COMPONENT BOUNDARIES

% Fuselage
fuseX = [-0.10, 0.80];
fuseY = [-fuselageWidth/2, fuselageWidth/2];
fuseZ = [-fuselageHeight/2, fuselageHeight/2];

% Horizontal tail
tailX = [0.66, 0.66+tailChord];
tailY = [-tailSpan/2, tailSpan/2];
tailZ = [-tailThickness/2, tailThickness/2];

% Vertical fin
finX = [0.66, 0.66+finChord];
finY = [-finThickness, 0];
finZ = [0, finHeight];

%% 4. PRINT PARAMETERS

fprintf('\nAIRCRAFT COMPONENT BOUNDARIES\n');

fprintf('Fuselage X: %.3f to %.3f m\n',...
    fuseX(1),fuseX(2));

fprintf('Horizontal tail X: %.3f to %.3f m\n',...
    tailX(1),tailX(2));

fprintf('Horizontal tail span: %.3f m\n',tailSpan);

fprintf('Vertical fin height: %.3f m\n',finHeight);

fprintf('Propeller radius: %.3f m\n',R);

%% 5. PROPELLER TO HORIZONTAL TAIL CHECK

fprintf('\n========================================\n');
fprintf(' PROPELLER - HORIZONTAL TAIL CHECK\n');
fprintf('========================================\n');

tailClearance = zeros(4,1);

for i = 1:4

    p = motorPositions(i,:);

    [tailClearance(i),projectedOverlap] = ...
        diskBoxClearance(p,R,tailX,tailY,tailZ);

    fprintf('\n%s:\n',motorNames{i});

    fprintf('Minimum geometric clearance: %.3f m\n',...
        tailClearance(i));

    if tailClearance(i) < 1e-6

        fprintf('WARNING: Physical intersection detected\n');

    else

        fprintf('RESULT: No physical intersection\n');

    end

    if projectedOverlap

        fprintf('NOTE: Propeller wake may interact with tail\n');

    else

        fprintf('No direct projected disk-tail overlap\n');

    end

end

%% 6. PROPELLER TO VERTICAL FIN CHECK

fprintf('\n========================================\n');
fprintf(' PROPELLER - VERTICAL FIN CHECK\n');
fprintf('========================================\n');

finClearance = zeros(4,1);

for i = 1:4

    p = motorPositions(i,:);

    [finClearance(i),projectedOverlap] = ...
        diskBoxClearance(p,R,finX,finY,finZ);

    fprintf('\n%s:\n',motorNames{i});

    fprintf('Minimum geometric clearance: %.3f m\n',...
        finClearance(i));

    if finClearance(i) < 1e-6

        fprintf('WARNING: Physical intersection detected\n');

    else

        fprintf('RESULT: No physical intersection\n');

    end

    if projectedOverlap

        fprintf('Potential wake-fin interaction\n');

    end

end

%% 7. PROPELLER TO FUSELAGE CHECK

fprintf('\n========================================\n');
fprintf(' PROPELLER - FUSELAGE CHECK\n');
fprintf('========================================\n');

fuseClearance = zeros(4,1);

for i = 1:4

    p = motorPositions(i,:);

    [fuseClearance(i),~] = ...
        diskBoxClearance(p,R,fuseX,fuseY,fuseZ);

    fprintf('\n%s:\n',motorNames{i});

    fprintf('Propeller-fuselage clearance: %.3f m\n',...
        fuseClearance(i));

    if fuseClearance(i) < 1e-6

        fprintf('WARNING: Potential intersection\n');

    else

        fprintf('RESULT: No geometric intersection\n');

    end

end

%% 8. MOTOR HUB TO FUSELAGE CHECK

fprintf('\n========================================\n');
fprintf(' MOTOR HUB - FUSELAGE CHECK\n');
fprintf('========================================\n');

hubClearance = zeros(4,1);

for i = 1:4

    p = motorPositions(i,:);

    dx = intervalDistance(p(1),fuseX);
    dy = intervalDistance(p(2),fuseY);
    dz = intervalDistance(p(3),fuseZ);

    hubClearance(i) = ...
        sqrt(dx^2+dy^2+dz^2)-hubRadius;

    fprintf('\n%s:\n',motorNames{i});

    fprintf('Hub clearance: %.3f m\n',hubClearance(i));

    if hubClearance(i) < 0

        fprintf('WARNING: Hub intersects fuselage envelope\n');

    else

        fprintf('RESULT: Hub geometrically clear\n');

    end

end

%% 9. PROPELLER TO PROPELLER SPATIAL CLEARANCE

fprintf('\n========================================\n');
fprintf(' PROPELLER-TO-PROPELLER CHECK\n');
fprintf('========================================\n');

pairClearance = zeros(6,1);

pairCount = 0;

for i = 1:4

    for j = i+1:4

        pairCount = pairCount+1;

        dx = abs(motorPositions(i,1)-motorPositions(j,1));

        dy = motorPositions(i,2)-motorPositions(j,2);

        dz = motorPositions(i,3)-motorPositions(j,3);

        centerDistanceYZ = sqrt(dy^2+dz^2);

        radialGap = max(0,centerDistanceYZ-2*R);

        pairClearance(pairCount) = ...
            sqrt(dx^2+radialGap^2);

        fprintf('\n%s-%s:\n',motorNames{i},motorNames{j});

        fprintf('Axial separation: %.3f m\n',dx);

        fprintf('Minimum disk separation: %.3f m\n',...
            pairClearance(pairCount));

        if pairClearance(pairCount) < 1e-6

            fprintf('WARNING: Swept disk intersection\n');

        elseif dx > 0 && radialGap == 0

            fprintf('NOTE: Parallel disks; axial clearance only\n');

        else

            fprintf('RESULT: No ideal disk intersection\n');

        end

    end

end

%% 10. SUMMARY

fprintf('\n========================================\n');
fprintf('       CLEARANCE ANALYSIS SUMMARY\n');
fprintf('========================================\n');

fprintf('Minimum tail clearance: %.3f m\n',...
    min(tailClearance));

fprintf('Minimum fin clearance: %.3f m\n',...
    min(finClearance));

fprintf('Minimum fuselage clearance: %.3f m\n',...
    min(fuseClearance));

fprintf('Minimum hub clearance: %.3f m\n',...
    min(hubClearance));

fprintf('Minimum propeller separation: %.3f m\n',...
    min(pairClearance));

%% 11. VISUALIZATION

figure('Name','VTOL Clearance Analysis',...
    'Color','w','Position',[100 100 1100 700]);

hold on;
grid on;
axis equal;

% Horizontal tail
[Xt,Yt] = meshgrid(tailX,tailY);

Zt = zeros(size(Xt));

surf(Xt,Yt,Zt,...
    'FaceColor',[0.9 0.4 0.1],...
    'FaceAlpha',0.7,...
    'EdgeColor','k');

% Vertical fin
[Xf,Zf] = meshgrid(finX,finZ);

Yf = -0.006*ones(size(Xf));

surf(Xf,Yf,Zf,...
    'FaceColor',[0.9 0.4 0.1],...
    'FaceAlpha',0.7,...
    'EdgeColor','k');

% Fuselage envelope
V = [
    fuseX(1) fuseY(1) fuseZ(1)
    fuseX(2) fuseY(1) fuseZ(1)
    fuseX(2) fuseY(2) fuseZ(1)
    fuseX(1) fuseY(2) fuseZ(1)
    fuseX(1) fuseY(1) fuseZ(2)
    fuseX(2) fuseY(1) fuseZ(2)
    fuseX(2) fuseY(2) fuseZ(2)
    fuseX(1) fuseY(2) fuseZ(2)
];

F = [
    1 2 3 4
    5 6 7 8
    1 2 6 5
    2 3 7 6
    3 4 8 7
    4 1 5 8
];

patch('Vertices',V,'Faces',F,...
    'FaceColor',[0.6 0.6 0.6],...
    'FaceAlpha',0.4);

% Propeller disks
theta = linspace(0,2*pi,150);

for i = 1:4

    mx = motorPositions(i,1);
    my = motorPositions(i,2);
    mz = motorPositions(i,3);

    cy = my+R*cos(theta);
    cz = mz+R*sin(theta);

    cx = mx*ones(size(theta));

    plot3(cx,cy,cz,'r','LineWidth',2);

    plot3(mx,my,mz,'ko',...
        'MarkerFaceColor','r',...
        'MarkerSize',6);

    text(mx,my,mz+0.025,motorNames{i},...
        'FontWeight','bold');

end

xlabel('X (m)');
ylabel('Y (m)');
zlabel('Z (m)');

title('VTOL Propeller and Tail Clearance Geometry');

view(35,25);

xlim([-0.2 1.0]);
ylim([-0.7 0.7]);
zlim([-0.4 0.5]);

saveas(gcf,'VTOL_Tail_Clearance.png');

savefig(gcf,'VTOL_Tail_Clearance.fig');

fprintf('\nClearance analysis completed.\n');

%% =========================================================
% LOCAL FUNCTION 1: DISTANCE TO AN INTERVAL
% =========================================================

function d = intervalDistance(x,bounds)

    d = max([bounds(1)-x,0,x-bounds(2)]);

end

%% =========================================================
% LOCAL FUNCTION 2: PROPELLER DISK TO RECTANGULAR BOX
% =========================================================

function [clearance,projectedOverlap] = ...
    diskBoxClearance(p,R,xBounds,yBounds,zBounds)

    dx = intervalDistance(p(1),xBounds);

    dy = intervalDistance(p(2),yBounds);

    dz = intervalDistance(p(3),zBounds);

    radialDistance = sqrt(dy^2+dz^2);

    radialGap = max(0,radialDistance-R);

    clearance = sqrt(dx^2+radialGap^2);

    projectedOverlap = radialDistance <= R;

end