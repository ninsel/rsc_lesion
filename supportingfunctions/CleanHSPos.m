function HSpos = CleanHSPos_behave(Tpos, boundingbox, jumpsize)
% HSpos = CleanHSPos_SLEAP(Tpos)
%
% input is a table made by first reading the DLC output (read table) and
% then changing the variable names using the following:
%        [~, ~, dnn] = xlsread(filename, 1, 'A1:M3');
%        TposNF.Properties.VariableNames = varnames;
%
% CleanHSpos finds jumps of radius > 10 and also points that fall outside
% of the bounding box. These points are removed. Then both the front headstage 
% and rear headstage points are averaged 
%
%
% HSpos is a n x 3 matrix of [framenumber headstage_xposition
% headstage_yposition]
%
% default "too big" jump size is 10 pixels (>90 cm/s)
%
% nei 3/22, 2/23
%

if nargin < 3
    jumpsize = 10;
end


%posfields = Tpos.Properties.VariableNames(3:end);

%first the front headstage points
xposF = Tpos.FrontHeadmount_x;
yposF = Tpos.FrontHeadmount_y;
front_xy = [xposF yposF];

inds2big = bigjump(front_xy, jumpsize);

front_xy(inds2big,:) = nan;
front_xy(inds2big+1,:) = nan;

ind_outofbounds = find(front_xy(:,1) < boundingbox(1,1)...
    | front_xy(:,1) > boundingbox(1,2)...
    | front_xy(:,2) < boundingbox(2,1)...
    | front_xy(:,2) > boundingbox(2,2));

front_xy(ind_outofbounds,:) = nan;



%next, the rear headsage points
xposR = Tpos.BackHeadmount_x;
yposR = Tpos.BackHeadmount_y;
rear_xy = [xposR yposR];

inds2big = bigjump(rear_xy, jumpsize);

rear_xy(inds2big,:) = nan;
rear_xy(inds2big+1,:) = nan;

ind_outofbounds = find(rear_xy(:,1) < boundingbox(1,1)...
    | rear_xy(:,1) > boundingbox(1,2)...
    | rear_xy(:,2) < boundingbox(2,1)...
    | rear_xy(:,2) > boundingbox(2,2));

rear_xy(ind_outofbounds,:) = nan;


HSpos = nanmean(cat(3, front_xy, rear_xy),3);

inds2big = bigjump(HSpos, jumpsize);

HSpos(inds2big,:) = nan;
HSpos(inds2big+1,:) = nan;

dbs = 1;

function inds2big = bigjump(xypos, jumpsize)

prepoints = xypos(1:end-1, :);
postpoints = xypos(2:end, :);

xc = postpoints(:,1) - prepoints(:,1);
yc = postpoints(:,2) - prepoints(:,2);

lindisp = sqrt(xc.^2 + yc.^2);

inds2big = find(lindisp > jumpsize);



