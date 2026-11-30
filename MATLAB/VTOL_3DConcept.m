
clc;
clear;
close all;

%% FOUR-MOTOR TAIL-SITTER VTOL
% Conceptual 3D geometry
%
% Cruise coordinates:
% X = longitudinal axis
% Y = wingspan axis
% Z = vertical axis
%
% Propeller axes are parallel to X.
% Aircraft rotates -90 degrees around Y for hover.

%% 1. AIRCRAFT PARAMETERS

b = 1.72;
Cr = 0.26;
Ct = 0.17;

fuselageLength = 0.90;
fuselageRadius = 0.055;

tailSpan = 0.55;
tailChord = 0.12;

verticalTailHeight = 0.18;
verticalTailChord = 0.16;

propDiameter = 14 * 0.0254;
propRadius = propDiameter / 2;

% Motor positions in cruise body coordinates
motorX = [0.06 0.06 0.22 0.22];
motorY = [-0.34 0.34 -0.34 0.34];
motorZ = [0 0 0 0];

%% 2. CALCULATE BASIC GEOMETRY

wingArea = b * (Cr + Ct) / 2;
AR = b^2 / wingArea;

%% 3. PLOT BOTH CONFIGURATIONS

figure('Color','w','Position',[50 100 1450 680]);

% Cruise
subplot(1,2,1);

drawAircraft(0, b, Cr, Ct, fuselageLength, ...
    fuselageRadius, tailSpan, tailChord, ...
    verticalTailHeight, verticalTailChord, ...
    motorX, motorY, motorZ, propRadius);

title('CRUISE CONFIGURATION');
xlabel('X - Longitudinal (m)');
ylabel('Y - Wingspan (m)');
zlabel('Z - Vertical (m)');
view(35,25);
axis equal;
grid on;
axis vis3d;

% Hover
subplot(1,2,2);

drawAircraft(-90, b, Cr, Ct, fuselageLength, ...
    fuselageRadius, tailSpan, tailChord, ...
    verticalTailHeight, verticalTailChord, ...
    motorX, motorY, motorZ, propRadius);

title('VERTICAL HOVER CONFIGURATION');
xlabel('X (m)');
ylabel('Y (m)');
zlabel('Z (m)');
view(35,25);
axis equal;
grid on;
axis vis3d;

sgtitle('FOUR-MOTOR TAIL-SITTER VTOL - CONCEPTUAL MODEL');

saveas(gcf,'VTOL_TailSitter_Configurations.png');

%% 4. PRINT DESIGN INFORMATION

fprintf('\n====================================\n');
fprintf(' FOUR-MOTOR TAIL-SITTER VTOL MODEL\n');
fprintf('====================================\n');

fprintf('Wingspan: %.2f m\n',b);
fprintf('Root chord: %.2f m\n',Cr);
fprintf('Tip chord: %.2f m\n',Ct);
fprintf('Wing area: %.4f m^2\n',wingArea);
fprintf('Aspect ratio: %.2f\n',AR);
fprintf('Fuselage length: %.2f m\n',fuselageLength);
fprintf('Propeller diameter: %.3f m\n',propDiameter);
fprintf('Number of motors: 4\n');
fprintf('Motor thrust axes: Longitudinal X\n');
fprintf('Hover rotation: -90 degrees about Y\n');

fprintf('\n3D conceptual model generated.\n');
fprintf('Image saved as VTOL_TailSitter_Configurations.png\n');

%% =========================================================
% LOCAL FUNCTION 1: DRAW COMPLETE AIRCRAFT
%% =========================================================

function drawAircraft(angleDeg,b,Cr,Ct,fusLength,...
    fusRadius,tailSpan,tailChord,finHeight,finChord,...
    motorX,motorY,motorZ,propR)

    hold on;

    theta = deg2rad(angleDeg);

    % Rotation about Y axis
    R = [cos(theta) 0 sin(theta);
         0          1 0;
        -sin(theta) 0 cos(theta)];

    %% MAIN WING

    y = linspace(-b/2,b/2,50);
    eta = linspace(0,1,30);

    [ETA,Y] = meshgrid(eta,y);

    localSpan = abs(Y)/(b/2);
    chord = Cr + (Ct-Cr).*localSpan;

    X = ETA.*chord;
    Z = zeros(size(X));

    drawSurface(X,Y,Z,R,[0.15 0.40 0.80]);

    %% FUSELAGE

    [CX,CY,CZ] = cylinder(fusRadius,30);

    XF = (CX-0.5)*fusLength - 0.12;
    YF = CY;
    ZF = CZ;

    drawSurface(XF,YF,ZF,R,[0.65 0.65 0.68]);

    %% HORIZONTAL TAIL

    yt = linspace(-tailSpan/2,tailSpan/2,30);
    et = linspace(0,1,20);

    [ET,YT] = meshgrid(et,yt);

    localTail = abs(YT)/(tailSpan/2);
    tailC = tailChord*(1-0.15*localTail);

    XT = -0.48 + ET.*tailC;
    ZT = zeros(size(XT));

    drawSurface(XT,YT,ZT,R,[0.85 0.35 0.20]);

    %% VERTICAL TAIL

    [EV,ZV] = meshgrid(linspace(0,1,20),...
                       linspace(0,finHeight,20));

    XV = -0.48 + EV.*finChord;
    YV = zeros(size(XV));

    drawSurface(XV,YV,ZV,R,[0.90 0.55 0.15]);

    %% FOUR MOTORS AND PROPELLERS

    t = linspace(0,2*pi,100);

    for k = 1:4

        mx = motorX(k);
        my = motorY(k);
        mz = motorZ(k);

        % Motor arm
        armX = [mx mx];
        armY = [0 my];
        armZ = [0 mz];

        P = R*[armX;armY;armZ];

        plot3(P(1,:),P(2,:),P(3,:),...
            'k-','LineWidth',4);

        % Motor body: cylinder along X
        [CYm,CZm,CXm] = cylinder(0.035,24);

        MX = mx + (CXm-0.5)*0.09;
        MY = my + CYm*0.035;
        MZ = mz + CZm*0.035;

        drawSurface(MX,MY,MZ,R,[0.20 0.20 0.20]);

        % Propeller disk outline in YZ plane
        px = mx*ones(size(t));
        py = my + propR*cos(t);
        pz = mz + propR*sin(t);

        P = R*[px;py;pz];

        plot3(P(1,:),P(2,:),P(3,:),...
            'r--','LineWidth',1.5);

        % Conceptual two-blade propeller
        bladeX = [mx mx];

        bladeY = [my-propR my+propR];
        bladeZ = [mz mz];

        P = R*[bladeX;bladeY;bladeZ];

        plot3(P(1,:),P(2,:),P(3,:),...
            'k-','LineWidth',2);

        bladeY = [my my];
        bladeZ = [mz-propR mz+propR];

        P = R*[bladeX;bladeY;bladeZ];

        plot3(P(1,:),P(2,:),P(3,:),...
            'k-','LineWidth',2);

    end

    %% LONGITUDINAL AXIS

    axisLineX = [-0.55 0.35];
    axisLineY = [0 0];
    axisLineZ = [0 0];

    P = R*[axisLineX;axisLineY;axisLineZ];

    plot3(P(1,:),P(2,:),P(3,:),...
        'b:','LineWidth',1.5);

    hold off;

end

%% =========================================================
% LOCAL FUNCTION 2: ROTATE AND DRAW SURFACES
%% =========================================================

function drawSurface(X,Y,Z,R,faceColor)

    P = R*[X(:)';Y(:)';Z(:)'];

    Xr = reshape(P(1,:),size(X));
    Yr = reshape(P(2,:),size(Y));
    Zr = reshape(P(3,:),size(Z));

    surf(Xr,Yr,Zr,...
        'FaceColor',faceColor,...
        'EdgeColor','none',...
        'FaceAlpha',0.90);

    hold on;

end
