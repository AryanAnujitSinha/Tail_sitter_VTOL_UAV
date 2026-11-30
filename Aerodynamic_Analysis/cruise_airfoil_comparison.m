
clc;
clear;
close all;

load('Airfoil_Comparison_Results.mat');

targetCL = 0.668;

fprintf('\n===== CRUISE CONDITION COMPARISON =====\n');
fprintf('Required CL = %.3f\n', targetCL);

for k = 1:length(airfoils)

    alpha = airfoils(k).alpha;
    CL = airfoils(k).CL;
    CD = airfoils(k).CD;
    Cm = airfoils(k).Cm;

    % Use the pre-stall comparison region only
    valid = alpha >= -2 & alpha <= 8;

    a = alpha(valid);
    cl = CL(valid);
    cd = CD(valid);
    cm = Cm(valid);

    % Remove duplicate CL values before interpolation
    [cl_sorted, idx] = sort(cl);
    a_sorted = a(idx);
    cd_sorted = cd(idx);
    cm_sorted = cm(idx);

    [cl_unique, ia] = unique(cl_sorted);

    if targetCL < min(cl_unique) || targetCL > max(cl_unique)
        fprintf('\n%s: Target CL outside available data range.\n', ...
            airfoils(k).name);
        continue;
    end

    cruiseAlpha = interp1(cl_unique, a_sorted(ia), targetCL);
    cruiseCD = interp1(cl_unique, cd_sorted(ia), targetCL);
    cruiseCm = interp1(cl_unique, cm_sorted(ia), targetCL);

    cruiseLD = targetCL / cruiseCD;

    fprintf('\n%s\n', airfoils(k).name);
    fprintf('Cruise angle of attack: %.3f degrees\n', cruiseAlpha);
    fprintf('Drag coefficient: %.5f\n', cruiseCD);
    fprintf('Lift-to-drag ratio: %.3f\n', cruiseLD);
    fprintf('Pitching moment coefficient: %.5f\n', cruiseCm);

end

fprintf('\n=======================================\n');
