
clc;
clear;
close all;

%% AIRFOIL COMPARISON - XFLR5 POLAR DATA

files = {
    "NACA 2412_T1_Re0.224_M0.00_N9.0.txt"
    "NACA 4412_T1_Re0.224_M0.00_N9.0.txt"
    "NACA 0012_T1_Re0.224_M0.00_N9.0.txt"
};

names = {
    "NACA 2412"
    "NACA 4412"
    "NACA 0012"
};

airfoils = struct();

%% IMPORT DATA

for k = 1:length(files)

    filename = files{k};

    if ~isfile(filename)
        error("File not found: %s", filename);
    end

    raw = readlines(filename);
    numericalData = [];

    for j = 1:length(raw)

        values = sscanf(raw(j), '%f');

        % Ignore headers and incomplete rows
        if numel(values) >= 5
            numericalData = [numericalData; values'];
        end

    end

    if isempty(numericalData)
        error("No valid polar data found in %s", filename);
    end

    % Extract first five columns
    alpha = numericalData(:,1);
    CL    = numericalData(:,2);
    CD    = numericalData(:,3);
    CDp   = numericalData(:,4);
    Cm    = numericalData(:,5);

    % Sort by angle of attack
    [alpha, idx] = sort(alpha);

    CL  = CL(idx);
    CD  = CD(idx);
    CDp = CDp(idx);
    Cm  = Cm(idx);

    % Store results
    airfoils(k).name = names{k};
    airfoils(k).alpha = alpha;
    airfoils(k).CL = CL;
    airfoils(k).CD = CD;
    airfoils(k).CDp = CDp;
    airfoils(k).Cm = Cm;
    airfoils(k).LD = CL ./ CD;

    fprintf("\n%s imported successfully\n", names{k});
    fprintf("Number of data points: %d\n", length(alpha));

end

%% PLOT COMPARISON GRAPHS

figure('Name','Airfoil Comparison','Color','w');

% 1. Lift coefficient
subplot(2,2,1);
hold on;
for k = 1:3
    plot(airfoils(k).alpha, airfoils(k).CL, ...
        'LineWidth',1.5);
end
xlabel('Angle of Attack (degrees)');
ylabel('Lift Coefficient (CL)');
title('Lift vs Angle of Attack');
legend(names,'Location','best');
grid on;

% 2. Drag coefficient
subplot(2,2,2);
hold on;
for k = 1:3
    plot(airfoils(k).alpha, airfoils(k).CD, ...
        'LineWidth',1.5);
end
xlabel('Angle of Attack (degrees)');
ylabel('Drag Coefficient (CD)');
title('Drag vs Angle of Attack');
legend(names,'Location','best');
grid on;

% 3. Lift-to-drag ratio
subplot(2,2,3);
hold on;
for k = 1:3
    plot(airfoils(k).alpha, airfoils(k).LD, ...
        'LineWidth',1.5);
end
xlabel('Angle of Attack (degrees)');
ylabel('CL/CD');
title('Aerodynamic Efficiency');
legend(names,'Location','best');
grid on;

% 4. Pitching moment
subplot(2,2,4);
hold on;
for k = 1:3
    plot(airfoils(k).alpha, airfoils(k).Cm, ...
        'LineWidth',1.5);
end
xlabel('Angle of Attack (degrees)');
ylabel('Moment Coefficient (Cm)');
title('Pitching Moment');
legend(names,'Location','best');
grid on;

sgtitle('NACA Airfoil Comparison at Re = 224,000');

%% PRINT SUMMARY

fprintf('\n========== AIRFOIL SUMMARY ==========\n');

for k = 1:3

    [maxLD, idxLD] = max(airfoils(k).LD);
    [maxCL, idxCL] = max(airfoils(k).CL);

    fprintf('\n%s\n', names{k});
    fprintf('Maximum CL/CD: %.3f\n', maxLD);
    fprintf('Angle at maximum CL/CD: %.2f degrees\n', ...
        airfoils(k).alpha(idxLD));
    fprintf('Maximum calculated CL: %.4f\n', maxCL);
    fprintf('Angle at maximum calculated CL: %.2f degrees\n', ...
        airfoils(k).alpha(idxCL));

end

fprintf('\n=====================================\n');

%% SAVE RESULTS

save('Airfoil_Comparison_Results.mat','airfoils');

exportgraphics(gcf,'Airfoil_Comparison.png', ...
    'Resolution',300);

disp('Comparison completed and results saved.');