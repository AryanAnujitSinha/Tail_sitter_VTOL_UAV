
clc;
clear;
close all;

%% TAIL-SITTER CORRECTED TRANSITION SIMULATION

% Aircraft parameters
p.mass = 3.47;
p.g = 9.81;
p.rho = 1.225;
p.S = 0.3698;
p.AR = 8;
p.CD0 = 0.025;
p.e = 0.8;

% Preliminary aerodynamic assumptions
p.CLalpha = 2*pi;
p.CLmax = 1.2;
p.CLmin = -0.8;
p.alphaStall = deg2rad(12);

% Propulsion
p.Tmax = 61.27;

% Simulation
dt = 0.02;
t = 0:dt:10;
N = length(t);

% Initial conditions
x = zeros(1,N);
z = zeros(1,N);
vx = zeros(1,N);
vz = zeros(1,N);
theta = zeros(1,N);

z(1) = 30;
theta(1) = pi/2;

% Recorded outputs
CL = zeros(1,N);
CD = zeros(1,N);
L = zeros(1,N);
D = zeros(1,N);
T = zeros(1,N);
alpha_deg = zeros(1,N);
airspeed = zeros(1,N);

%% MAIN SIMULATION LOOP

for k = 1:N-1

    % Prescribed aircraft pitch transition
    theta(k) = pi/2 * (1 - t(k)/10);

    % Airspeed
    V = hypot(vx(k),vz(k));
    airspeed(k) = V;

    % Flight path angle
    gamma = atan2(vz(k),vx(k));

    % Angle of attack
    if V > 1
        alpha = theta(k) - gamma;
    else
        alpha = 0;
    end

    alpha_deg(k) = rad2deg(alpha);

    % Stall-aware aerodynamic model
    alphaLimited = max(-p.alphaStall, ...
                       min(p.alphaStall,alpha));

    CLraw = p.CLalpha * alphaLimited;

    if alpha > p.alphaStall
        CLraw = p.CLmax * cos( ...
            min(alpha-p.alphaStall,pi/2-p.alphaStall));
    elseif alpha < -p.alphaStall
        CLraw = p.CLmin * cos( ...
            min(abs(alpha)-p.alphaStall,pi/2-p.alphaStall));
    end

    CL(k) = max(p.CLmin,min(p.CLmax,CLraw));

    % Drag coefficient
    CD(k) = p.CD0 + CL(k)^2/(pi*p.e*p.AR);

    if abs(alpha) > p.alphaStall
        CD(k) = CD(k) + ...
            0.15*sin(min(abs(alpha)-p.alphaStall,pi/2))^2;
    end

    % Dynamic pressure
    qbar = 0.5*p.rho*V^2;

    % Aerodynamic forces
    L(k) = qbar*p.S*CL(k);
    D(k) = qbar*p.S*CD(k);

    % Smoothly reduce thrust from hover to cruise
    thrustFraction = 1 - 0.7*(t(k)/10);
    T(k) = (p.mass*p.g)*thrustFraction;

    % Thrust components
    Tx = T(k)*cos(theta(k));
    Tz = T(k)*sin(theta(k));

    % Lift and drag components
    Lx = -L(k)*sin(gamma);
    Lz = L(k)*cos(gamma);

    Dx = -D(k)*cos(gamma);
    Dz = -D(k)*sin(gamma);

    % Equations of motion
    ax = (Tx + Lx + Dx)/p.mass;
    az = (Tz + Lz + Dz)/p.mass - p.g;

    % Numerical integration
    vx(k+1) = vx(k) + ax*dt;
    vz(k+1) = vz(k) + az*dt;

    x(k+1) = x(k) + vx(k)*dt;
    z(k+1) = z(k) + vz(k)*dt;

end

theta(N) = 0;
airspeed(N) = hypot(vx(N),vz(N));

%% RESULTS

fprintf('\n====================================\n');
fprintf(' CORRECTED TRANSITION SIMULATION\n');
fprintf('====================================\n');

fprintf('Initial altitude: %.2f m\n',z(1));
fprintf('Final altitude: %.2f m\n',z(end));
fprintf('Altitude change: %.2f m\n',z(end)-z(1));
fprintf('Final forward velocity: %.2f m/s\n',vx(end));
fprintf('Final vertical velocity: %.2f m/s\n',vz(end));
fprintf('Final airspeed: %.2f m/s\n',airspeed(end));
fprintf('Maximum lift: %.2f N\n',max(L));
fprintf('Maximum drag: %.2f N\n',max(D));
fprintf('Maximum angle of attack: %.2f degrees\n', ...
    max(abs(alpha_deg)));

%% PLOTS

figure('Name','Tail-Sitter Transition Results');

subplot(3,2,1);
plot(t,z,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Altitude (m)');
title('Altitude');
grid on;

subplot(3,2,2);
plot(t,vx,'LineWidth',1.5);
hold on;
plot(t,vz,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Velocity (m/s)');
legend('Forward','Vertical');
title('Velocity');
grid on;

subplot(3,2,3);
plot(t,rad2deg(theta),'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Pitch (degrees)');
title('Pitch Transition');
grid on;

subplot(3,2,4);
plot(t,alpha_deg,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Angle of attack (degrees)');
title('Angle of Attack');
grid on;

subplot(3,2,5);
plot(t,L,'LineWidth',1.5);
hold on;
plot(t,D,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Force (N)');
legend('Lift','Drag');
title('Aerodynamic Forces');
grid on;

subplot(3,2,6);
plot(t,T,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Thrust (N)');
title('Thrust Schedule');
grid on;

sgtitle('Preliminary Tail-Sitter Transition Analysis');

saveas(gcf,'Corrected_Transition_Results.png');

fprintf('\nSimulation completed.\n');
fprintf('Plot saved as Corrected_Transition_Results.png\n');
