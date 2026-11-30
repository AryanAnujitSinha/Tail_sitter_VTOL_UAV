clc;
clear;

filename = "NACA 2412_T1_Re0.224_M0.00_N9.0.txt";

data = readlines(filename);

disp("First 25 lines of the XFLR5 export:");
disp(data(1:min(25, numel(data))));