
clc;
clear;
close all;

%% VTOL AIRFOIL GEOMETRY ANALYSIS

% Airfoil specifications: NACA 4-digit
% [Maximum camber, camber position, thickness]

airfoils = [
    0.02 0.40 0.12;  % NACA 2412
    0.04 0.40 0.12;  % NACA 4412
    0.00 0.00 0.12   % NACA 0012
];

names = {'NACA 2412','NACA 4412','NACA 0012'};

% Chordwise coordinates
x = linspace(0,1,150);

%% GENERATE AND PLOT AIRFOILS

figure('Name','VTOL Airfoil Comparison');

for k = 1:3

    m = airfoils(k,1);
    p = airfoils(k,2);
    t = airfoils(k,3);

    % Thickness distribution
    yt = 5*t*( ...
        0.2969*sqrt(x) ...
        - 0.1260*x ...
        - 0.3516*x.^2 ...
        + 0.2843*x.^3 ...
        - 0.1015*x.^4);

    % Camber line
    yc = zeros(size(x));
    dyc = zeros(size(x));

    if m ~= 0

        front = x < p;
        rear = x >= p;

        yc(front) = m/p^2 .* ...
            (2*p*x(front)-x(front).^2);

        yc(rear) = m/(1-p)^2 .* ...
            ((1-2*p)+2*p*x(rear)-x(rear).^2);

        dyc(front) = 2*m/p^2 .* (p-x(front));

        dyc(rear) = 2*m/(1-p)^2 .* (p-x(rear));

    end

    theta = atan(dyc);

    % Upper and lower surfaces
    xu = x - yt.*sin(theta);
    yu = yc + yt.*cos(theta);

    xl = x + yt.*sin(theta);
    yl = yc - yt.*cos(theta);

    % Plot
    subplot(1,3,k);

    plot(xu,yu,'b','LineWidth',2);
    hold on;

    plot(xl,yl,'r','LineWidth',2);

    plot(x,yc,'k--','LineWidth',1);

    axis equal;
    grid on;

    xlabel('Chord / c');
    ylabel('Thickness / c');

    title(names{k});

    legend('Upper surface','Lower surface', ...
        'Camber line','Location','best');

end

sgtitle('NACA Airfoil Geometry Comparison');

%% AERODYNAMIC OPERATING CONDITIONS

rho = 1.225;
V = 15;
mu = 1.789e-5;

b = 1.72;
Cr = 0.26;
Ct = 0.17;

S = b*(Cr+Ct)/2;

lambda = Ct/Cr;

MAC = (2/3)*Cr * ...
    (1+lambda+lambda^2)/(1+lambda);

Re = rho*V*MAC/mu;

MTOW = 3.47;
g = 9.81;

W = MTOW*g;

q = 0.5*rho*V^2;

CL_required = W/(q*S);

%% DISPLAY RESULTS

fprintf('\n===== AIRFOIL ANALYSIS =====\n');

fprintf('Wing area: %.4f m^2\n',S);

fprintf('Taper ratio: %.4f\n',lambda);

fprintf('Mean aerodynamic chord: %.4f m\n',MAC);

fprintf('Reynolds number: %.0f\n',Re);

fprintf('Dynamic pressure: %.2f Pa\n',q);

fprintf('Required cruise CL: %.3f\n',CL_required);
