%% MAIN SCRIPT
% Sophia Phelan

clc; clear; close all;

%% ===== DATA SELECTION/IMPORT FROM GRIB ===== %
% Select data by year and by month. For months:
% 1: January
% 2: February
% ...
% 12: December
%
% For PRESSURE, levels are in hPa. 
% Converted and calculated into altitude from:
%   https://www.engineeringtoolbox.com/standard-atmosphere-d_604.html
% 
% ----- 51 km: Upper stratosphere -----
% 2  hPa - 44.2 km
% 3  hPa - 39.9 km
% 5  hPa - 37.7 km
% 7  hPa - 35.5 km
% 10 hPa - 32.2 km
% 20 hPa - 27.0 km
% 30 hPa - 24.2 km
% ----- 11 km: Lower stratosphere ----- 

% Selection
years = [2021 2022 2023 2024 2025];
months = [1 2 3 4 5 6 7 8 9 10 11 12];
pressures = [2 3 5 7 10 20 30];

% SKIP IF THE DATA IS ALREADY SAVED!!!!!!!!!!!!
%run ImportData.m

%% ===== RUN ANALYSIS ===== %

filename = fullfile('Processed_Data','extracted_data.h5');
outputDir = 'Results';

if ~exist(outputDir,'dir')
    mkdir(outputDir); 
end

% pressures = [2 3 5 7 10 20 30];
% years = 2021:2025;

assert(isfile(filename),['HDF5 not found. Run from the project root, ' ...
    'with Processed_Data/extracted_data.h5 present.']);

D = Build_Monthly_Climatology(filename,pressures,years);

save(fullfile(outputDir,'ERA5_Monthly_2021_2025.mat'),'D','-v7.3');

%% ===== MAKE AND SAVE PLOTS ===== %

Analyze_Seasonal_Atmosphere(D,outputDir);
Analyze_Transport(D,outputDir);
Analyze_Emission_Environments(D,outputDir);

fprintf('Finished. Outputs in %s\n',outputDir);
