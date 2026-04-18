clc

powers = 10:10:100;

find_system('Task1_idealSystem','LookUnderMasks', 'all','BlockType', 'Constant')

for P = powers
    set_param('Task1_idealSystem/ Solar Power Rating', 'Value',num2str(P))
    simOut = sim('Task1_idealSystem');
    soc = simOut.logsout.get('Task1_idealSystem/').Values.Data;

    if all(soc > SOC_min)
        fprintf('Minimum power: %d kW\n', P);
        break
    end
end