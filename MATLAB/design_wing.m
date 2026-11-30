
clc;
clear;
close all;

%% TAIL-SITTER VTOL - WING DESIGN

% Design parameters (metres)
b = 1.72;       % Wingspan
Cr = 0.26;      % Root chord
Ct = 0.17;      % Tip chord

% Wing calculations
S = b * (Cr + Ct) / 2;
AR = b^2 / S;

%% Wing geometry - top view

x = [-b/2, 0, b/2, b/2, 0, -b/2];
y = [-Ct/2, -Cr/2, -Ct/2, ...
      Ct/2, Cr/2, Ct/2];

figure;

fill(x, y, [0.3 0.6 0.85]);

hold on;
plot([x x(1)], [y y(1)], 'k-', ...
    'LineWidth', 2);

axis equal;
grid on;

xlabel('Wingspan direction (m)');
ylabel('Chord direction (m)');

title('Tail-Sitter VTOL - Preliminary Wing Planform');

%% Display results

fprintf('WING DESIGN RESULTS\n');
fprintf('-------------------------\n');
fprintf('Wingspan: %.2f m\n', b);
fprintf('Root chord: %.2f m\n', Cr);
fprintf('Tip chord: %.2f m\n', Ct);
fprintf('Wing area: %.4f m^2\n', S);
fprintf('Aspect ratio: %.2f\n', AR);
