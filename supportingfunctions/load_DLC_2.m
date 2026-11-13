function Tpos = load_DLC_2(filenames)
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

    % several different formats. Have to be flexible.
    raw = readlines(namefile);
    row1 = strtrim(strsplit(raw(1), ','));
    row2 = strtrim(strsplit(raw(2), ','));
    row3 = strtrim(strsplit(raw(3), ','));
    row4 = strtrim(strsplit(raw(4), ','));

    opts = detectImportOptions(namefile);

    %one DLC format: "x" and "x2" -- annoying
    if strcmpi(row3{1}, 'coords')

        for j = 1:length(row3)
            bodycode = 1;
            if strcmp(row3{j}(end), '2')
                bodycode = 2;
                row3{j}=row3{j}(1:end-1);
            end
            varnames{j} = ['Body' num2str(bodycode) '_' row2{j} '_' row3{j}];
        end

        %other DLC format: "Rat1 & Rat2"
    elseif strcmp(row3{1}, 'bodyparts')
        for j = 2:length(row3)
            bodycode = dnn{2,j}(end);
            varnames{j} = ['Body' bodycode '_' row3{j} '_' row4{j}];
        end

        % DIPLOMAT -- no "coords" column
    elseif strcmp(row3{1}, 'x')
        %        [~, ~, dnn] = xlsread(namefile, 1, 'A1:AE3');
        for j = 1:length(row1)
            row2{j} = erase(row2{j}, '.'); 
            varnames{j} = [row1{j} '_' row2{j} '_' row3{j}];            
        end

        %varnames = varnames(1:end-1);

    end


%     elseif contains(row1{1}, 'Body') & contains(row1{1},'x')
%         colNames = row1;
%         opts.DataLines = [2 Inf];
%         opts.VariableNamesLine = 0;
%     elseif contains(row1{1}, 'x')
%         colNames = strcat('Body1_', row1);
%         opts.DataLines = [2 Inf];
%         opts.VariableNamesLine = 0;
%     end

    T = readtable(namefile, opts);
%    T.Properties.VariableNames = colNames;

    emptyheaders = find(cellfun(@isempty,varnames));
    for k = 1:length(emptyheaders)
        varnames{emptyheaders(k)} = 'empty';
    end

    opts.EmptyLineRule = 'read';  %THIS TURNS OUT TO BE VERY IMPORTANT FOR DLC FILES WITH EMPTY ROWS!!!!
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
