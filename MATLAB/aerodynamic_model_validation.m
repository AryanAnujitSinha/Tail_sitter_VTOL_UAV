
clc;
clear;
close all;

%% AIRFOIL AERODYNAMIC MODEL VALIDATION
% Preliminary analytical approximation.
% Not a substitute for measured airfoil polars.

%% PARAMETERS

CLalpha = 2*pi;

CLmax = 1.2;
CLmin = -0.8;

CD0 = 0.025;
e = 0.80;
AR = 8.0;

% Assumed stall angle
alphaStall = deg2rad(12);

%% ANGLE OF ATTACK RANGE

alphaDeg = -30:0.1:30;
alpha = deg2rad(alphaDeg);

CL = zeros(size(alpha));
CD = zeros(size(alpha));

%% LIFT AND DRAG MODEL

for k = 1:length(alpha)

    a = alpha(k);

    if abs(a) <= alphaStall

        % Linear pre-stall region
        CL(k) = CLalpha*a;

        CL(k) = max(CLmin,min(CLmax,CL(k)));

    else

        % Simplified post-stall approximation
        if a > alphaStall

            CL(k) = CLmax*cos(...
                (a-alphaStall)*pi/...
                (2*(pi/2-alphaStall)));

        else

            CL(k) = CLmin*cos(...
                (abs(a)-alphaStall)*pi/...
                (2*(pi/2-alphaStall)));

        end

    end

    % Induced and baseline drag
    CD(k) = CD0 + CL(k)^2/(pi*e*AR);

    % Additional drag after stall
    if abs(a) > alphaStall
        CD(k) = CD(k) + ...
            0.15*sin(abs(a)-alphaStall)^2;
    end

end

%% PLOT LIFT CURVE

figure('Color','w');

plot(alphaDeg,CL,'LineWidth',2);

xlabel('Angle of Attack (degrees)');
ylabel('Lift Coefficient (CL)');

title('Preliminary Stall-Aware Lift Model');

grid on;

%% PLOT DRAG CURVE

figure('Color','w');

plot(alphaDeg,CD,'LineWidth',2);

xlabel('Angle of Attack (degrees)');
ylabel('Drag Coefficient (CD)');

title('Preliminary Drag Model');

grid on;

%% PRINT IMPORTANT VALUES

fprintf('\n====================================\n');
fprintf(' AERODYNAMIC MODEL VALIDATION\n');
fprintf('====================================\n');

fprintf('Assumed stall angle: %.2f degrees\n',...
    rad2deg(alphaStall));

fprintf('Maximum lift coefficient: %.2f\n',CLmax);

fprintf('Maximum negative lift coefficient: %.2f\n',CLmin);

fprintf('Lift slope: %.3f per radian\n',CLalpha);

fprintf('Aspect ratio: %.2f\n',AR);

fprintf('\nAerodynamic model generated.\n');
