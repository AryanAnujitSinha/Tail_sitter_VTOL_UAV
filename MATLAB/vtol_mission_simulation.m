
clc;
clear;
close all;

%% AIRCRAFT PARAMETERS
m = 3.47;                 % Aircraft mass (kg)
g = 9.81;
W = m*g;

cruise_speed = 15;        % m/s
mission_range = 5000;     % metres
climb_height = 30;        % metres
vertical_speed = 1.5;    % m/s
dt = 0.1;                 % Time step

%% THRUST ESTIMATION
T_hover = W;
T_design = 1.8*W;

fprintf('\n===== VTOL THRUST ESTIMATION =====\n');
fprintf('Hover thrust required: %.2f N\n',T_hover);
fprintf('Design thrust target: %.2f N\n',T_design);
fprintf('Target thrust-to-weight ratio: 1.8\n');

%% PHASE 1: INITIAL HOVER
t1 = 0:dt:5;
v1 = zeros(size(t1));
h1 = zeros(size(t1));
x1 = zeros(size(t1));

%% PHASE 2: VERTICAL CLIMB
t2 = dt:dt:climb_height/vertical_speed;
v2 = zeros(size(t2));
h2 = vertical_speed*t2;
x2 = zeros(size(t2));

%% PHASE 3: TRANSITION
transition_time = 10;
t3 = dt:dt:transition_time;
v3 = cruise_speed*(t3/transition_time);
h3 = climb_height*ones(size(t3));
x3 = 0.5*(cruise_speed/transition_time)*t3.^2;

%% PHASE 4: FORWARD CRUISE
transition_distance = 0.5*cruise_speed*transition_time;
cruise_distance = mission_range-transition_distance;
cruise_time = cruise_distance/cruise_speed;

t4 = dt:dt:cruise_time;
v4 = cruise_speed*ones(size(t4));
h4 = climb_height*ones(size(t4));
x4 = transition_distance+cruise_speed*t4;

%% PHASE 5: VERTICAL DESCENT
descent_time = climb_height/vertical_speed;
t5 = dt:dt:descent_time;
v5 = zeros(size(t5));
h5 = climb_height-vertical_speed*t5;
x5 = mission_range*ones(size(t5));

%% PHASE 6: LANDING
t6 = dt:dt:5;
v6 = zeros(size(t6));
h6 = zeros(size(t6));
x6 = mission_range*ones(size(t6));

%% COMBINE FLIGHT PHASES
time = [t1, ...
        t1(end)+t2, ...
        t1(end)+t2(end)+t3, ...
        t1(end)+t2(end)+t3(end)+t4, ...
        t1(end)+t2(end)+t3(end)+t4(end)+t5, ...
        t1(end)+t2(end)+t3(end)+t4(end)+t5(end)+t6];

velocity = [v1,v2,v3,v4,v5,v6];
altitude = [h1,h2,h3,h4,h5,h6];
distance = [x1,x2,x3,x4,x5,x6];

%% MISSION RESULTS
total_time = time(end);

fprintf('\n===== VTOL MISSION SIMULATION =====\n');
fprintf('Mission distance: %.2f km\n',distance(end)/1000);
fprintf('Maximum altitude: %.2f m\n',max(altitude));
fprintf('Maximum velocity: %.2f m/s\n',max(velocity));
fprintf('Total mission time: %.2f minutes\n',total_time/60);

%% FLIGHT PROFILE PLOTS
figure;
plot(time,altitude,'LineWidth',2);
xlabel('Time (seconds)');
ylabel('Altitude (m)');
title('VTOL Altitude Profile');
grid on;

figure;
plot(time,velocity,'LineWidth',2);
xlabel('Time (seconds)');
ylabel('Velocity (m/s)');
title('VTOL Velocity Profile');
grid on;

figure;
plot(time,distance/1000,'LineWidth',2);
xlabel('Time (seconds)');
ylabel('Distance (km)');
title('VTOL Mission Distance');
grid on;

figure;
plot(distance/1000,altitude,'LineWidth',2);
xlabel('Horizontal Distance (km)');
ylabel('Altitude (m)');
title('VTOL Flight Path');
grid on;

%% PHASE SUMMARY
fprintf('\n===== FLIGHT PHASES =====\n');
fprintf('Initial hover: 5 seconds\n');
fprintf('Vertical climb: %.2f seconds\n',climb_height/vertical_speed);
fprintf('Transition: %.2f seconds\n',transition_time);
fprintf('Forward cruise: %.2f seconds\n',cruise_time);
fprintf('Vertical descent: %.2f seconds\n',descent_time);
fprintf('Landing hover: 5 seconds\n');
