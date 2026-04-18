% Final MATLAB script to automate Task 1: Microgrid on Mars
modelName = 'Task1_idealSystem'; 

% --- 1. LOAD THE DATA ---
disp('Loading Mars profile data...');
try
    load('profileData.mat');
    disp('Data loaded successfully.');
catch
    error('Could not find profileData.mat. Make sure it is in your Current Folder next to the script.');
end

% --- 2. Load the model ---
load_system('C:\Users\Navid\Downloads\Task1_idealSystem.slx');

% --- 3. Define the search space ---
solarRatings_kW = 20:10:100; % Increments of 10kW
initialSOCs_pct = 0:10:100;  % Increments of 10%

% Preallocate arrays to store results
maxRuns = length(solarRatings_kW) * length(initialSOCs_pct);
rec_SOC = zeros(maxRuns, 1);
rec_Solar = zeros(maxRuns, 1);
rec_Success = false(maxRuns, 1);

rowIdx = 1;
disp('Starting Design Space Exploration... This may take a moment.');

% --- 4. Iterate through combinations ---
for soc = initialSOCs_pct
    for solar = solarRatings_kW
        
        % Safely configure the simulation inputs without altering your saved .slx file
        simIn = Simulink.SimulationInput(modelName);
        simIn = simIn.setBlockParameter([modelName, '/Solar'], 'power_rating', num2str(solar));
        simIn = simIn.setBlockParameter([modelName, '/Battery'], 'initSOC', num2str(soc));
        
        try
            % Run the simulation quietly
            simOut = sim(simIn, 'ShowProgress', 'off');
            
            % Check WHY the simulation stopped
            % If it reached 7 sols, the StopEvent is 'ReachedStopTime'
            stopEvent = simOut.SimulationMetadata.ExecutionInfo.StopEvent;
            isSuccessful = strcmp(stopEvent, 'ReachedStopTime');
            
            % Record the result
            rec_SOC(rowIdx) = soc;
            rec_Solar(rowIdx) = solar;
            rec_Success(rowIdx) = isSuccessful;
            
            if isSuccessful
                fprintf('--> SUCCESS: %d%% Initial SOC requires Minimum Solar: %d kW\n', soc, solar);
                rowIdx = rowIdx + 1;
                break; % Found the minimum solar for this SOC, skip testing higher solar ratings
            else
                fprintf('Failed: %d%% SOC, %d kW Solar (Battery died early)\n', soc, solar);
            end
            
        catch ME
            fprintf('Error during simulation for %d%% SOC, %d kW: %s\n', soc, solar, ME.message);
        end
        
        rowIdx = rowIdx + 1;
    end
end

% --- 5. Compile and Analyze Results ---
rec_SOC = rec_SOC(1:rowIdx-1);
rec_Solar = rec_Solar(1:rowIdx-1);
rec_Success = rec_Success(1:rowIdx-1);

resultsTable = table(rec_SOC, rec_Solar, rec_Success, ...
    'VariableNames', {'InitialSOC', 'SolarRating', 'Success'});

disp(' ');
disp('--- All Successful Minimum Configurations ---');
successes = resultsTable(resultsTable.Success == true, :);
disp(successes);

if ~isempty(successes)
    % Find the absolute minimum solar rating across all successful runs
    [absoluteMinSolar, idx] = min(successes.SolarRating);
    optimalSOC = successes.InitialSOC(idx);
    
    fprintf('\n*** TASK 1 COMPLETE ***\n');
    fprintf('The overall MINIMUM solar power rating is: %d kW (Starting at %d%% SOC)\n', absoluteMinSolar, optimalSOC);
else
    disp('No successful configurations found. You may need to check the simulation parameters.');
end
