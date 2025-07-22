function Tpos = load_DLC(filenames)
% Tpos = load_DLC(filenames)
%
% Creates a table (or cell array of tables) for each DLC csv file entered
% in "filenames"
%
% Important: "EmptyLineRule" must be set to "read" (see line 55)
%
% nei 5/2025

if isa(filenames, 'cell')
    Tpos = cell(length(filenames),1);
else
    filenames = {filenames};
    Tpos = cell(1,1);
end

for i = 1:length(filenames)
    namefile = filenames{i};
    [~, ~, dnn] = xlsread(namefile, 1, 'A1:AE4');
    % several different formats. Have to be flexible. 
    
    dcue = dnn{3,1};

    %one DLC format: "x" and "x2" -- annoying
    if strcmp(dcue, 'coords')
           for j = 2:size(dnn,2)
                bodycode = 1;
                if strcmp(dnn{3,j}(end), '2')
                    bodycode = 2;
                    dnn{3,j}=dnn{3,j}(1:end-1);
                end
                varnames{j} = ['Body' num2str(bodycode) '_' dnn{2,j} '_' dnn{3,j}];
           end
    %other DLC format: "Rat1 & Rat2"
    elseif strcmp(dcue, 'bodyparts')
        for j = 2:size(dnn,2)
            bodycode = dnn{2,j}(end);
            varnames{j} = ['Body' bodycode '_' dnn{3,j} '_' dnn{4,j}];
        end

    % DIPLOMAT -- no "coords" column
    elseif strcmp(dcue, 'x')
%        [~, ~, dnn] = xlsread(namefile, 1, 'A1:AE3');
        for j = 1:size(dnn,2)
            varnames{j} = [dnn{1,j} '_' dnn{2,j} '_' dnn{3,j}];
        end
        varnames = varnames(1:end-1);
    end

    emptyheaders = find(cellfun(@isempty,varnames));
    for k = 1:length(emptyheaders)
        varnames{emptyheaders(k)} = 'empty';
    end

    opts = detectImportOptions(filenames{i});  %THIS TURNS OUT TO BE VERY IMPORTANT FOR DLC FILES WITH EMPTY ROWS!!!!
    opts.EmptyLineRule = 'read';
%    setvartypes(opts, 'double'); %only works >v2023
    for j = 1:length(opts.VariableTypes)
        opts.VariableTypes{j} = 'double';
    end
    Tpos{i} = readtable(filenames{i}, opts);
    Tpos{i}.Properties.VariableNames = varnames(1:size(Tpos{i},2));
end

if i == 1
    Tpos = Tpos{1};
end
