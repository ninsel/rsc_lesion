function [be_start_end, be_identcode, be_who, be_ident, sess_se] = processBORIStriadNeg(filename, posnegbehave)
%
%
%[start_end identcode who] = processBORIS(filename, posnegbehave)
%
% takes the BORIS file and processes it into... 
%OUTPUTS:
% be_start_end: start-end times of each behavior
% be_identcode: the number associated with that particular behavior (-1 to 4?)
% be_who: which degu is responsible for the event
% be_ident: the actual name of the behavior
% sess_se: the start and end times of the session
%
% INPUTS:
% filename: the name of the BORIS events file (should include the directory) 
% posnegbehave: a containers object. It should have one event name ("START") mapped
% to the value 98 (the session start) and one (e.g., "STOP") mapped to value 99 (the
% session end)
%
% nei 12/18
%
%  -- Feb 2024: BORIS changed their events file format. Program now tests
%  which format and handles table accordingly
%  -- Feb 2025: furher "fixes" to catch-up with BORIS table formating
%  -- Jun 2026: bug fix for the "old" way of triad 



%% READ THE FILE
[ppdata] = readcell(filename);

receivedcode = 0; %default is that we don't use "received"


%% Main indices and matrices

%BORIS changed its events format. The following sets the approproate
%columns
% WARNING: This could dstill change! May need a deeper revamp of the code
% to accommodate legacy and new BORIS versions
if strcmp(ppdata{1,2}, 'Observation date')
    if strcmp(ppdata{1,7}, 'Time offset (s)')
        ppdata = ppdata(:, [14 10 11 13]);
    else
        ppdata = ppdata(:, [13 9 10 12]);
    end    
else
    ppdata = ppdata(:,[1 5 6 9]); % we only need these 4 columns of data
end

col_ts = 1; %timestamp column 
col_sub = 2; %subject column
col_behav = 3; %behavior column
col_startend = 4; %start-end column


%find the name of the start and end session codes
values = posnegbehave.values;
keys = posnegbehave.keys;
v = [values{:}];
indkey_start = find(v == 98);
indkey_end = find(v == 99);
startkey = keys{indkey_start};
endkey = keys{indkey_end};
%the following code showed [~,~,ppdata]=readxls(filename);
%changed due to the output of readxls with R2020 matlab compatibility not
%necesitating the third output of readxls


b_start_ind = find(strcmpi(startkey, ppdata(:,col_behav))); %may be different for different experiments!
b_end_ind = find(strcmpi(endkey, ppdata(:,col_behav)));

if isempty(b_start_ind) %if no "start", then find "start" of the first behavior
    b_start_ind = find(strcmpi('START', ppdata(:,col_startend)));
    b_start_ind = b_start_ind(1);
elseif length(b_start_ind) > 1
    b_start_ind = b_start_ind(1);
end
if isempty(b_end_ind)
    b_end_ind = size(ppdata,1);
elseif length(b_end_ind) > 1
    b_end_ind = b_end_ind(end);
end

if ischar(ppdata{b_start_ind,col_ts})
    sess_se = [str2num(ppdata{b_start_ind,col_ts}) str2num(ppdata{b_end_ind, col_ts})];
else
    sess_se = [ppdata{b_start_ind,col_ts} ppdata{b_end_ind, col_ts}];
end

ppdata = ppdata(b_start_ind:b_end_ind,:);

%find all of the behavior start and end times
bstarts = find(strcmp('START', ppdata(:,col_startend)));
bends = find(strcmp('STOP', ppdata(:,col_startend)));



%% DIVERGENCE FOR DIFFERENT STYLES

%Now things get interesting. 3-animal Boris has been scored in two
%different ways:
%   1) The receiving animal was explicitely labeled as "Receiving"
%   2) The receiving animal was incorporated into the animal number
%   (e.g., 0-2 is degu A acting on degu C
%



%RECEIVING STYLE 1
sf = strfind(ppdata(:,col_behav), 'Receiving');
b_receive = find(~cellfun(@isempty, sf));

if length(b_receive) > 0
    receivedcode = 1;
    %find indices for initiators and receivers
    bstarts_init = setdiff(bstarts, b_receive);
    bstarts_rec = intersect(bstarts, b_receive);
    bends_init = setdiff(bends, b_receive);
    bends_rec = intersect(bends, b_receive);

    behav_nr = cell(length(bstarts_rec), 1);
    for m = 1:length(bstarts_rec)
        behav_name = ppdata{bstarts_rec(m), col_behav};
        behav_name_nr = strsplit(behav_name);
        behav_nr{m} = behav_name_nr{2};
    end
else
    bstarts_init = bstarts;
    bends_init = bends;
end
    receivedtimes = str2num([ppdata{bestarts_rec, col_ts}]);
% receiving is taken care of



allsub = find(cellfun(@isstr,ppdata(:, col_sub)));%
whoops = unique(ppdata(allsub,col_sub));          % All unique animal IDs
whoops = whoops(find(~cellfun(@isempty,whoops))); %remove empty IDs

%lwho = length(whoops); %
   lwho = 3;

% RECEIVING STYLE 2
%
% In other cases (2 above) the id code matched the <digit>-<digit>
% format
% This relies on a different "receiver" format--will be rejoined later

if length(whoops) > 4
    dbs = 1;
end

for i = 1:length(whoops)
    isMatch(i) = ~isempty(regexp(whoops{i}, '^\d-\d$', 'once'));
    if isMatch(i)
        whoopssub(i,1) = str2num(whoops{i}(1)); %first digit
        whoopssub(i,2) = str2num(whoops{i}(end));%last digit
        lwho = 3; %in this case, number of animals will always be set to 3
    end
end



%         %Sometimes the second degu doesn't behave! (or the first one doesn't)
%         %This if statement was added to ensure that we always assume at least 2
%         %degus, and that degu "1" and "2" are ordered correctly
if lwho == 1
    lwho = 2;
    newwhoops = cell(2,1);
    if ~isempty(strfind(whoops{1}, '1'))
        newwhoops{1} = whoops{1};
    elseif ~isempty(strfind(whoops{1}, '2'))
        newwhoops{2} = whoops{1};
    end
    whoops = newwhoops;
end



be_start_end = nan(1500,2);
be_identcode = nan(1500,1);
be_who = zeros(1500,3);
be_ident = cell(1500,1);




%Loop through the behavior events, adding them to the start_end matrix and
%identity cell array

for j = 1:length(bstarts_init)
    % enter timestamp as start time of behavior
    if ischar(ppdata{bstarts_init(j), col_ts})
        be_start_end(j,1) = str2num(ppdata{bstarts_init(j), col_ts});
    else
        be_start_end(j,1) = ppdata{bstarts_init(j), col_ts};
    end

    % enter the identity of the behavior
    be_ident{j} = ppdata{bstarts_init(j), col_behav};
    be_ident{j} = strip(be_ident{j});

    % enter the identity code
    if isKey(posnegbehave, lower(be_ident{j}))
        be_identcode(j) = posnegbehave(lower(be_ident{j}));
    else
        be_identcode(j) = nan;
    end

       % now enter the end time
    indsamebehav = find(strcmp(ppdata{bstarts_init(j), col_behav}, ppdata(bends_init, col_behav)) & bends_init > bstarts_init(j));
    if ~isempty(indsamebehav)
        if ischar(ppdata{bends_init(indsamebehav(1)), col_ts})
            be_start_end(j,2) = str2num(ppdata{bends_init(indsamebehav(1)), col_ts});
        else
            be_start_end(j,2) = ppdata{bends_init(indsamebehav(1)), col_ts};
        end
    end


%% Again workig with different styles, enter the subject
    imiss = ismissing(ppdata{bstarts_init(j), col_sub});
    % Only assigning subjects for cases where this a subject
    if length(imiss) > 1 | imiss == 0  %ISMISSING CHANGED BEHAVIOR IN MATLAB v2022a 

        % RECEIVED STYLE 1
        if receivedcode
            for k = 1:lwho                                       
                if strcmpi(ppdata{bstarts_init(j), col_sub}, whoops{k})
                    be_who(j,k) = 1;
                end

                % sometimes received code was entered before (but at the
                % same timestamp) as the behavior start code. We need to
                % look for any received that initiate at the same time or
                % later 

                next_received = bstarts_rec(receivedtimes >= be_start_end(j,1));
                curbehav = erase(ppdata{bstarts_init(j), col_behav}(1:5), ' ');
                indsamebehav_rec = bstarts_rec(strcmpi(curbehav, behav_nr));                    
                ind_next_received = intersect(next_received, indsamebehav_rec);
                if j == 4
                    dbs = 1;
                end
                    if ~isempty(ind_next_received)
                        if ppdata{ind_next_received(1), col_ts} < be_start_end(j,2)                        
    %                       ind_same_received = find(cellfun(@isempty, same_received));                      
                            for k = 1:lwho
                                if strcmpi(ppdata{ind_next_received(1), col_sub}, whoops{k})                                    
                                    be_who(j,k) = -1;
                                end
                            end
                        end
                    end
            end
        % RECEIVED STYLE 2
        elseif sum(isMatch) > 0
            for k = 1:length(whoops)
                if strcmpi(ppdata{bstarts(j), col_sub}, whoops{k})
                    cursub = whoopssub(k,:);
                    be_who(j,cursub(1)+1,1) = 1;
                    if ~isnan(cursub(2)) & cursub(2) ~= cursub(1)
                        be_who(j,cursub(2)+1) = -1;
                    end
                end
            end
        % Default (2 animal) 
        else
            for k = 1:length(whoops)
                if strcmpi(ppdata{bstarts_init(j), col_sub}, whoops{k})
                    be_who(j,k) = 1;
                end
            end
        end
    end
dbs = 1;
end

%if size(be_who,3) == 1
%    dbs = 1;
%end


dbs = 1;


