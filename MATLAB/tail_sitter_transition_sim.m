
clc;
clear;
close all;

%% FOUR-MOTOR TAIL-SITTER
% Simplified 2D longitudinal transition simulation
%
% States:
% 1. Forward position X
% 2. Altitude Z
% 3. Forward velocity Vx
% 4. Vertical velocity Vz
%
% Pitch:
% 90 degrees = vertical hover
% 0 degrees  = horizontal cruise

%% 1. AIRCRAFT PARAMETERS

p.mass = 3.47;             % kg
p.g = 9.81;                % m/s^2

p.S = 0.3698;              % Wing area (m^2)
p.AR = 8.0;                % Aspect ratio
p.rho = 1.225;             % Air density (kg/m^3)

p.CD0 = 0.025;             % Assumed zero-lift drag coefficient
p.e = 0.80;                % Assumed Oswald efficiency
p.CLmax = 1.2;             % Assumed maximum lift coefficient

p.Tmax = 61.27;            % Maximum design thrust target (N)

p.transitionTime = 10;     % Transition duration (seconds)

%% 2. INITIAL CONDITIONS

X0 = 0;
Z0 = 30;                   % Initial altitude (m)

Vx0 = 0;
Vz0 = 0;

initialState = [X0; Z0; Vx0; Vz0];

%% 3. RUN DYNAMIC SIMULATION

simulationTime = [0 20];

options = odeset('RelTol',1e-6,'AbsTol',1e-8);

[t,state] = ode45( ...
    @(t,s) tailSitterDynamics(t,s,p), ...
    simulationTime, initialState, options);

X = state(:,1);
Z = state(:,2);
Vx = state(:,3);
Vz = state(:,4);

%% 4. CALCULATE FLIGHT PARAMETERS

speed = sqrt(Vx.^2 + Vz.^2);

pitch = zeros(size(t));

for k = 1:length(t)
    pitch(k) = max(0,90*(1-t(k)/p.transitionTime));
end

%% 5. CALCULATE AERODYNAMIC PARAMETERS

lift = zeros(size(t));
drag = zeros(size(t));
thrust = zeros(size(t));
alpha = zeros(size(t));

for k = 1:length(t)

    gamma = atan2(Vz(k),max(abs(Vx(k)),0.001));

    theta = deg2rad(pitch(k));

    alpha(k) = theta-gamma;

    V = speed(k);

    q = 0.5*p.rho*V^2;

    CL = max(-p.CLmax,min(p.CLmax,2*pi*alpha(k)));

    CD = p.CD0 + CL^2/(pi*p.e*p.AR);

    lift(k) = q*p.S*CL;
    drag(k) = q*p.S*CD;

    if theta > deg2rad(8)

        Trequired = ...
            (p.mass*p.g + drag(k)*sin(gamma) ...
            - lift(k)*cos(gamma))/sin(theta);

        thrust(k) = max(0,min(p.Tmax,Trequired));

    else

        thrust(k) = drag(k)+0.5;

    end

end

%% 6. DISPLAY RESULTS

fprintf('\n====================================\n');
fprintf(' TAIL-SITTER TRANSITION SIMULATION\n');
fprintf('====================================\n');

fprintf('Initial altitude: %.2f m\n',Z0);
fprintf('Transition duration: %.2f seconds\n',p.transitionTime);

fprintf('Final forward velocity: %.2f m/s\n',Vx(end));
fprintf('Final total speed: %.2f m/s\n',speed(end));

fprintf('Final altitude: %.2f m\n',Z(end));
fprintf('Altitude change: %.2f m\n',Z(end)-Z0);

fprintf('Maximum altitude: %.2f m\n',max(Z));
fprintf('Minimum altitude: %.2f m\n',min(Z));

fprintf('Maximum thrust used: %.2f N\n',max(thrust));
fprintf('Final lift: %.2f N\n',lift(end));
fprintf('Aircraft weight: %.2f N\n',p.mass*p.g);

%% 7. FLIGHT TRAJECTORY

figure('Color','w');

plot(X,Z,'LineWidth',2);

xlabel('Forward Distance (m)');
ylabel('Altitude (m)');

title('Tail-Sitter Flight Transition Trajectory');

grid on;

%% 8. VELOCITY

figure('Color','w');

plot(t,Vx,'LineWidth',2);
hold on;
plot(t,Vz,'LineWidth',2);
plot(t,speed,'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Velocity (m/s)');

title('Aircraft Velocity During Transition');

legend('Forward velocity','Vertical velocity','Total speed');
grid on;

%% 9. ALTITUDE

figure('Color','w');

plot(t,Z,'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Altitude (m)');

title('Altitude During Transition');

grid on;

%% 10. PITCH ANGLE

figure('Color','w');

plot(t,pitch,'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Pitch Angle (degrees)');

title('Aircraft Pitch Transition');

grid on;

%% 11. THRUST AND AERODYNAMIC FORCES

figure('Color','w');

plot(t,thrust,'LineWidth',2);
hold on;
plot(t,lift,'LineWidth',2);
plot(t,drag,'LineWidth',2);

xlabel('Time (seconds)');
ylabel('Force (N)');

title('Thrust, Lift and Drag During Transition');

legend('Thrust','Lift','Drag');
grid on;

fprintf('\nSimulation completed.\n');

%% ====================================================
% DYNAMIC EQUATIONS
%% ====================================================

function ds = tailSitterDynamics(t,s,p)

    X = s(1);
    Z = s(2);
    Vx = s(3);
    Vz = s(4);

    V = sqrt(Vx^2+Vz^2);

    % Prescribed pitch schedule
    theta = deg2rad(90*max(0,1-t/p.transitionTime));

    % Flight path angle
    gamma = atan2(Vz,max(abs(Vx),0.001));

    % Angle of attack
    alpha = theta-gamma;

    % Dynamic pressure
    q = 0.5*p.rho*V^2;

    % Simplified lift and drag coefficients
    CL = max(-p.CLmax,min(p.CLmax,2*pi*alpha));

    CD = p.CD0 + CL^2/(pi*p.e*p.AR);

    % Aerodynamic forces
    L = q*p.S*CL;
    D = q*p.S*CD;

    % Thrust control
    if theta > deg2rad(8)

        Trequired = ...
            (p.mass*p.g + D*sin(gamma)-L*cos(gamma)) ...
            /sin(theta);

        T = max(0,min(p.Tmax,Trequired));

    else

        T = D+0.5;

    end

    % Forces in horizontal and vertical directions
    Fx = T*cos(theta)-D*cos(gamma)-L*sin(gamma);

    Fz = T*sin(theta)-D*sin(gamma) ...
        +L*cos(gamma)-p.mass*p.g;

    % Translational acceleration
    ax = Fx/p.mass;
    az = Fz/p.mass;

    % State derivatives
    ds = [Vx; Vz; ax; az];

end
