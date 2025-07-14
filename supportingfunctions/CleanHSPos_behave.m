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



