mdl = 'room_thermostat';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); open_system(mdl);

% 1) Blocks
add_block('simulink/Sources/Constant', [mdl '/Setpoint'], 'Value', '22', 'Position', [30 40 80 70]);
add_block('simulink/Sources/Constant', [mdl '/Outside'],  'Value', '10', 'Position', [250 140 300 170]);
add_block('simulink/Math Operations/Sum', [mdl '/Error'], 'Inputs', '+-', 'Position', [130 45 160 75]);
add_block('simulink/Discontinuities/Relay', [mdl '/Heater'], ...
    'OnSwitchValue', '1', 'OffSwitchValue', '-1', ...
    'OnOutputValue', '20', 'OffOutputValue', '0', 'Position', [210 40 270 80]);
add_block('simulink/Math Operations/Sum', [mdl '/HeatBalance'], 'Inputs', '++-', 'Position', [340 85 370 135]);
add_block('simulink/Math Operations/Gain', [mdl '/Gain'], 'Gain', '0.05', 'Position', [410 60 460 100]);
add_block('simulink/Continuous/Integrator', [mdl '/Integrator'], 'InitialCondition', '15', 'Position', [500 60 550 100]);
add_block('simulink/Sinks/Scope', [mdl '/Scope'], 'Position', [620 60 670 100]);

% 2) Wiring
add_line(mdl, 'Setpoint/1',    'Error/1');
add_line(mdl, 'Error/1',       'Heater/1');
add_line(mdl, 'Heater/1',      'HeatBalance/1');
add_line(mdl, 'Outside/1',     'HeatBalance/2');
add_line(mdl, 'HeatBalance/1', 'Gain/1');
add_line(mdl, 'Gain/1',        'Integrator/1');
add_line(mdl, 'Integrator/1',  'Scope/1');
add_line(mdl, 'Integrator/1',  'Error/2',       'autorouting', 'on');
add_line(mdl, 'Integrator/1',  'HeatBalance/3', 'autorouting', 'on');

% 3) Run
set_param(mdl, 'StopTime', '120');
save_system(mdl);
open_system([mdl '/Scope']);
sim(mdl);
