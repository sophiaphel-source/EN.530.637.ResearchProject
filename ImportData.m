%% STEP 1: import data
% Converts giant grib file into MATLAB-accessible format 

% IMPORTANT: assumes desired pressure levels and times of interest are
% already specified in the workspace!

% ===== FILE LOCATIONS ===== %

gribFile = 'ERA5_Data\data.grib';
outputFile = 'Processed_Data\extracted_data.h5';
scriptFile = fullfile(pwd, 'extract_grib.py');
configFile = fullfile(pwd, 'grib_config.json');


% ===== PYTHON EXECUTABLE AND CONDA LIBRARY PATHS ===== %

condaRoot = 'C:\Users\sophi\miniconda3';
envPath = fullfile(condaRoot, 'envs', 'grib');
pythonExe = fullfile(envPath, 'python.exe');

% Add the Conda DLL directories to Windows PATH
dllPaths = {
    fullfile(envPath, 'Library', 'bin')
    fullfile(envPath, 'Scripts')
    envPath
    fullfile(condaRoot, 'Library', 'bin')
};

% Preserve existing Windows PATH
oldPath = getenv('PATH');
newPath = strjoin([dllPaths; {oldPath}], pathsep);
setenv('PATH', newPath);

% ===== CREATE CONFIGURATION FILE ===== %

config.grib_file = gribFile;
config.output_file = outputFile;

config.years = years;
config.months = months;
config.pressures = pressures;

jsonText = jsonencode(config);

fid = fopen(configFile, 'w');

assert(fid ~= -1, 'Could not create configuration file.');

fprintf(fid, '%s', jsonText);

fclose(fid);


% ===== RUN PYTHON EXTRACTION ===== %

command = sprintf('"%s" "%s" "%s"', ...
    pythonExe, scriptFile, configFile);

fprintf('\nStarting GRIB extraction...\n');

[status, cmdout] = system(command);

fprintf('%s\n', cmdout);

if status ~= 0
    error('GRIB extraction failed. Check Python output above.');
end


% ===== CONFIRM OUTPUT ===== %

if isfile(outputFile)

    fprintf('\nExtraction successful!\n');
    fprintf('Output file: %s\n', outputFile);

else

    error('Output file was not created.');

end
