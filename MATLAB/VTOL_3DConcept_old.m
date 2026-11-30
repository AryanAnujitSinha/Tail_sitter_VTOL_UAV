
clc;
clear;
close all;

%% =========================================================
%  TAIL-SITTER VTOL UAV - 3D CONCEPTUAL AIRCRAFT MODEL
%  Preliminary engineering visualization
%
%  X = Longitudinal direction
%  Y = Wingspan direction
%  Z = Vertical direction
%% =========================================================

%% 1. AIRCRAFT PARAMETERS

b = 1.72;                 % Wingspan (m)
Cr = 0.26;                % Root chord (m)
Ct = 0.17;                % Tip chord (m)

fuselageLength = 0.90;
fuselageWidth = 0.10;
fuselageHeight = 0.11;

tailSpan = 0.55;
tailChord = 0.12;

numberOfMotors = 4;

propDiameter = 14*0.0254;
propRadius = propDiameter/2;

S = b*(Cr+Ct)/2;

%% 2. MAIN WING GEOMETRY

y = linspace(-b/2,b/2,50);

chord = Cr-(Cr-Ct)*abs(y)/(b/2);

[Xwing,Ywing] = meshgrid([0 1],y);

Xwing = Xwing.*repmat(chord(:),1,2);
Zwing = zeros(size(Xwing));

%% 3. FUSELAGE GEOMETRY

xf = linspace(-0.45,0.45,60);
theta = linspace(0,2*pi,40);

[TH,XF] = meshgrid(theta,xf);

radius = 0.5*fuselageWidth .* ...
    (0.25+0.75*sin(pi*(XF+0.45)/fuselageLength));

YF = radius.*cos(TH);

ZF = radius.*sin(TH)*fuselageHeight/fuselageWidth;

%% 4. HORIZONTAL TAIL

tailX = 0.34;

yt = linspace(-tailSpan/2,tailSpan/2,30);

[XT,YT] = meshgrid([0 1],yt);

XT = tailX + XT.*repmat(tailChord*ones(size(yt(:))),1,2);

ZT = 0.015*ones(size(XT));

%% 5. VERTICAL TAIL

verticalHeight = 0.18;
verticalChord = 0.16;

XV = tailX + [0 verticalChord verticalChord 0];

YV = zeros(1,4);

ZV = [0 0 verticalHeight verticalHeight];

%% 6. MOTOR POSITIONS

motorX = [-0.20 0.20 -0.20 0.20];

motorY = [-0.34 -0.34 0.34 0.34];

motorZ = 0.045;

%% 7. MAIN 3D AIRCRAFT MODEL

figure('Color','w','Position',[100 100 1200 800]);

hold on;
grid on;
axis equal;

% Main wing upper surface
surf(Xwing,Ywing,Zwing+0.012,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

% Main wing lower surface
surf(Xwing,Ywing,Zwing-0.012,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

% Fuselage
surf(XF,YF,ZF,...
    'FaceColor',[0.75 0.75 0.78],...
    'EdgeColor','none');

% Horizontal tail
surf(XT,YT,ZT,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

% Vertical tail
patch(XV,YV,ZV,...
    [0.15 0.40 0.80],...
    'EdgeColor','none');

%% 8. MOTOR SUPPORT ARMS

for i = 1:numberOfMotors

    plot3([0 motorX(i)],...
          [0 motorY(i)],...
          [0 motorZ],...
          'k-','LineWidth',4);

end

%% 9. MOTORS AND PROPELLERS

for i = 1:numberOfMotors

    % Motor body
    [xm,ym,zm] = cylinder(0.035,30);

    zm = zm*0.07-0.035;

    xm = xm+motorX(i);
    ym = ym+motorY(i);
    zm = zm+motorZ;

    surf(xm,ym,zm,...
        'FaceColor',[0.25 0.25 0.25],...
        'EdgeColor','none');

    % Propeller disk outline
    angle = linspace(0,2*pi,100);

    xp = motorX(i)+propRadius*cos(angle);
    yp = motorY(i)+propRadius*sin(angle);
    zp = (motorZ+0.04)*ones(size(angle));

    plot3(xp,yp,zp,'r--','LineWidth',1.2);

    % Two propeller blades
    bladeAngle = [0 pi/2];

    for j = 1:2

        a = bladeAngle(j);

        plot3([motorX(i) ...
               motorX(i)+propRadius*cos(a)],...
              [motorY(i) ...
               motorY(i)+propRadius*sin(a)],...
              [motorZ+0.04 motorZ+0.04],...
              'k-','LineWidth',2.5);

    end

    % Motor labels
    text(motorX(i),motorY(i),motorZ+0.12,...
        sprintf('M%d',i),...
        'FontWeight','bold',...
        'FontSize',10);

end

%% 10. MAIN VIEW SETTINGS

xlabel('Longitudinal X (m)');
ylabel('Wingspan Y (m)');
zlabel('Vertical Z (m)');

title('Tail-Sitter VTOL UAV - 3D Conceptual Model');

view(35,25);

camlight;
lighting gouraud;

xlim([-0.55 0.55]);
ylim([-1.0 1.0]);
zlim([-0.2 0.35]);

hold off;

%% SAVE MAIN 3D VIEW

exportgraphics(gcf,'VTOL_3D_Isometric.png',...
    'Resolution',300);

%% 11. ENGINEERING VIEWS

figure('Color','w','Position',[100 100 1500 500]);

% TOP VIEW
subplot(1,3,1);

hold on;

surf(Xwing,Ywing,Zwing,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

plot3(motorX,motorY,...
    motorZ*ones(1,4),'ro','MarkerFaceColor','r');

for i = 1:4

    plot([0 motorX(i)],[0 motorY(i)],...
        'k-','LineWidth',2);

    viscircles([motorX(i) motorY(i)],propRadius,...
        'Color','r','LineStyle','--');

end

axis equal;
view(0,90);
xlabel('X (m)');
ylabel('Y (m)');
title('TOP VIEW');
grid on;

% FRONT VIEW
subplot(1,3,2);

hold on;

surf(Xwing,Ywing,Zwing,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

surf(XF,YF,ZF,...
    'FaceColor',[0.75 0.75 0.78],...
    'EdgeColor','none');

axis equal;
view(0,0);
xlabel('X (m)');
zlabel('Z (m)');
title('FRONT VIEW');
grid on;

% SIDE VIEW
subplot(1,3,3);

hold on;

surf(XF,YF,ZF,...
    'FaceColor',[0.75 0.75 0.78],...
    'EdgeColor','none');

surf(XT,YT,ZT,...
    'FaceColor',[0.15 0.40 0.80],...
    'EdgeColor','none');

patch(XV,YV,ZV,...
    [0.15 0.40 0.80],...
    'EdgeColor','none');

axis equal;
view(90,0);
xlabel('Y (m)');
zlabel('Z (m)');
title('SIDE VIEW');
grid on;

%% SAVE ENGINEERING VIEWS

exportgraphics(gcf,'VTOL_Engineering_Views.png',...
    'Resolution',300);

%% 12. DESIGN INFORMATION

fprintf('\n====================================\n');
fprintf('  VTOL AIRCRAFT 3D CONCEPTUAL MODEL\n');
fprintf('====================================\n');

fprintf('Wingspan: %.2f m\n',b);
fprintf('Root chord: %.2f m\n',Cr);
fprintf('Tip chord: %.2f m\n',Ct);
fprintf('Wing area: %.4f m^2\n',S);

fprintf('Fuselage length: %.2f m\n',...
    fuselageLength);

fprintf('Horizontal tail span: %.2f m\n',...
    tailSpan);

fprintf('Vertical tail height: %.2f m\n',...
    verticalHeight);

fprintf('Number of motors: %d\n',...
    numberOfMotors);

fprintf('Propeller diameter: %.2f inches\n',...
    propDiameter/0.0254);

fprintf('\n3D visualization completed.\n');
fprintf('Main view and engineering views saved.\n');
