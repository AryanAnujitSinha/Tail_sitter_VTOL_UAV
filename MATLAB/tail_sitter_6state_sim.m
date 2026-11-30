
clc;
clear;
close all;

%% FOUR-MOTOR TAIL-SITTER
% Simplified 2D longitudinal flight dynamics
%
% States:
% X, Z, Vx, Vz, theta, q
%
% theta = 90 degrees: vertical orientation
% theta = 0 degrees: horizontal orientation
%
% This is a preliminary simulation, not a validated
% aircraft flight-control model.

%% 1. AIRCRAFT PARAMETERS

p.mass = 3.47;
p.g = 9.81;
p.rho = 1.225;

p.S = 0.3698;
p.AR = 8.0;

p.CD0 = 0.025;
p.e = 0.80;

p.CLalpha = 2*pi;
p.CLmax = 1.20;
p.CLmin = -0.80;

p.Tmax = 61.27;

% Preliminary pitch inertia assumption.
% Must eventually be calculated from actual mass distribution.
p.Iyy = 0.35;

%% 2. TRANSITION CONTROL PARAMETERS

p.transitionTime = 10;

% Pitch controller parameters
p.wn = 2.0;
p.zeta = 1.0;

%% 3. INITIAL CONDITIONS

X0 = 0;
Z0 = 30;

Vx0 = 0;
Vz0 = 0;

theta0 = pi/2;
q0 = 0;

initialState = [X0; Z0; Vx0; Vz0; theta0; q0];

%% 4. SOLVE DYNAMIC MODEL

simulationTime = [0 20];

options = odeset('RelTol',1e-6,...
                 'AbsTol',1e-8,...
                 'MaxStep',0.05);

[t,state] = ode45(...
    @(t,s) aircraftDynamics(t,s,p),...
    simulationTime,initialState,options);

%% 5. EXTRACT STATES

X = state(:,1);
Z = state(:,2);

Vx = state(:,3);
Vz = state(:,4);

theta = state(:,5);
q = state(:,6);

speed = sqrt(Vx.^2 + Vz.^2);

pitchDeg = rad2deg(theta);
pitchRateDeg = rad2deg(q);

%% 6. RECONSTRUCT FLIGHT FORCES

n = length(t);

thrust = zeros(n,1);
lift = zeros(n,1);
drag = zeros(n,1);
CLvalues = zeros(n,1);
alphaDeg = zeros(n,1);

for k = 1:n

    [T,L,D,CL,alpha] = calculateForces(...
        state(k,:)',p);

    thrust(k) = T;
    lift(k) = L;
    drag(k) = D;

    CLvalues(k) = CL;
    alphaDeg(k) = rad2deg(alpha);

end

%% 7. DISPLAY RESULTS

fprintf('\n====================================\n');
fprintf(' SIX-STATE TAIL-SITTER SIMULATION\n');
fprintf('====================================\n');

fprintf('Initial altitude: %.2f m\n',Z0);
fprintf('Final altitude: %.2f m\n',Z(end));

fprintf('Altitude change: %.2f m\n',Z(end)-Z0);

fprintf('Final forward velocity: %.2f m/s\n',Vx(end));
fprintf('Final vertical velocity: %.2f m/s\n',Vz(end));

fprintf('Final total speed: %.2f m/s\n',speed(end));

fprintf('Final pitch angle: %.2f degrees\n',pitchDeg(end));

fprintf('Final pitch rate: %.2f deg/s\n',...
    pitchRateDeg(end));

fprintf('Maximum thrust: %.2f N\n',max(thrust));

fprintf('Maximum lift: %.2f N\n',max(lift));

fprintf('Maximum drag: %.2f N\n',max(drag));

fprintf('Maximum angle of attack: %.2f degrees\n',...
    max(alphaDeg));

fprintf('Minimum altitude: %.2f m\n',min(Z));

%% 8. FLIGHT TRAJECTORY

figure('Color','w');

plot(X,Z,'LineWidth',2);

xlabel('Horizontal Position (m)');
ylabel('Altitude (m)');

title('Tail-Sitter Flight Trajectory');

grid on;

%% 9. VELOCITY

figure('Color','w');

plot(t,Vx,'LineWidth',2);
hold on;
plot(t,Vz,'LineWidth',2);
plot(t,speed,'LineWidth',2);

xlabel('Time (s)');
ylabel('Velocity (m/s)');

title('Flight Velocity');

legend('Forward velocity','Vertical velocity',...
       'Total speed');

grid on;

%% 10. ALTITUDE

figure('Color','w');

plot(t,Z,'LineWidth',2);

xlabel('Time (s)');
ylabel('Altitude (m)');

title('Altitude During Transition');

grid on;

%% 11. PITCH DYNAMICS

figure('Color','w');

plot(t,pitchDeg,'LineWidth',2);

xlabel('Time (s)');
ylabel('Pitch Angle (degrees)');

title('Aircraft Pitch Response');

grid on;

%% 12. PITCH RATE

figure('Color','w');

plot(t,pitchRateDeg,'LineWidth',2);

xlabel('Time (s)');
ylabel('Pitch Rate (deg/s)');

title('Pitch Rate During Transition');

grid on;

%% 13. AERODYNAMIC FORCES

figure('Color','w');

plot(t,thrust,'LineWidth',2);
hold on;

plot(t,lift,'LineWidth',2);
plot(t,drag,'LineWidth',2);

xlabel('Time (s)');
ylabel('Force (N)');

title('Thrust, Lift and Drag');

legend('Thrust','Lift','Drag');

grid on;

%% 14. ANGLE OF ATTACK AND LIFT COEFFICIENT

figure('Color','w');

subplot(2,1,1);

plot(t,alphaDeg,'LineWidth',2);

ylabel('Angle of Attack (degrees)');
title('Aerodynamic Conditions');

grid on;

subplot(2,1,2);

plot(t,CLvalues,'LineWidth',2);

xlabel('Time (s)');
ylabel('Lift Coefficient');

grid on;

fprintf('\nSix-state simulation completed.\n');

%% =========================================================
% FUNCTION 1: AIRCRAFT DYNAMICS
%% =========================================================

function ds = aircraftDynamics(t,s,p)

    Vx = s(3);
    Vz = s(4);

    theta = s(5);
    q = s(6);

    [T,L,D,~,~] = calculateForces(s,p);

    V = sqrt(Vx^2 + Vz^2);

    if V > 0.01
        gamma = atan2(Vz,Vx);
    else
        gamma = 0;
    end

    % Translational forces in inertial coordinates
    Fx = T*cos(theta) ...
         - D*cos(gamma) ...
         - L*sin(gamma);

    Fz = T*sin(theta) ...
         - D*sin(gamma) ...
         + L*cos(gamma) ...
         - p.mass*p.g;

    ax = Fx/p.mass;
    az = Fz/p.mass;

    % Desired pitch schedule
    thetaCommand = deg2rad(90*...
        max(0,1-t/p.transitionTime));

    qCommand = -deg2rad(90)/p.transitionTime;

    if t >= p.transitionTime
        qCommand = 0;
    end

    % Simplified idealized attitude controller
    angularAcceleration = ...
        p.wn^2*(thetaCommand-theta) ...
        + 2*p.zeta*p.wn*(qCommand-q);

    % Pitch dynamics
    qDot = angularAcceleration;

    % State derivatives
    ds = [Vx;
          Vz;
          ax;
          az;
          q;
          qDot];

end

%% =========================================================
% FUNCTION 2: AERODYNAMIC AND PROPULSIVE FORCES
%% =========================================================

function [T,L,D,CL,alpha] = calculateForces(s,p)

    Vx = s(3);
    Vz = s(4);

    theta = s(5);

    V = sqrt(Vx^2 + Vz^2);

    if V > 0.01
        gamma = atan2(Vz,Vx);
    else
        gamma = 0;
    end

    % Angle of attack
    alpha = theta-gamma;

    % Dynamic pressure
    qbar = 0.5*p.rho*V^2;

    % Simplified lift model with coefficient limits
    CL = p.CLalpha*alpha;

    CL = max(p.CLmin,min(p.CLmax,CL));

    % Drag polar
    CD = p.CD0 + CL^2/(pi*p.e*p.AR);

    % Aerodynamic forces
    L = qbar*p.S*CL;
    D = qbar*p.S*CD;

    % Simplified thrust control
    if theta > deg2rad(8)

        denominator = max(sin(theta),0.01);

        Trequired = ...
            (p.mass*p.g ...
            + D*sin(gamma) ...
            - L*cos(gamma))/denominator;

        T = max(0,min(p.Tmax,Trequired));

    else

        % Cruise thrust approximately balances drag
        T = min(p.Tmax,D+0.5);

    end

end
