function posdata = Clean_PosData(posdata, jumpsize, smoothwindow, interprolateflag)
% posdata = Clean_PosData(posdata, jumpsize, smoothwindow, interprolateflag)
%
% one of many functions just like it that takes an n x 2 matrix of position
% data and then removes points that are too long (if not is empty), smooths
% using a gaussian of smoothwindow
% (if not isempty) and interprolates missing values (if interprolateflag
% = 1 -- this will be automatic if smoothflag is 1 because data cannot be
% smoothed with missing values).
%
% dependencies include fastsmooth  (uses Matlab's "fillmissing")
%
% nei 6/2025
%

if nargin < 4
    interprolateflag = 1;
end

if ~isempty(jumpsize)
    for i = 1:4 % repeat this 4 times to clear 4 cycles of "too large" jumps
        prepoints = posdata(1:end-1, :);
        postpoints = posdata(2:end, :);

        xc = postpoints(:,1) - prepoints(:,1);
        yc = postpoints(:,2) - prepoints(:,2);
 
        lindisp = sqrt(xc.^2 + yc.^2);
    
        inds2big = find(lindisp > jumpsize);
    
        posdata(inds2big,:) = nan;
        posdata(inds2big+1,:) = nan;
    end

end        

if ~isempty(smoothwindow) | interprolateflag
    posdata(:,1) = fillmissing(posdata(:,1), 'linear');
    posdata(:,2) = fillmissing(posdata(:,2), 'linear');
end

if ~isempty(smoothwindow)
    posdata(:,1) = fastsmooth(posdata(:,1), smoothwindow, 3);
    posdata(:,2) = fastsmooth(posdata(:,2), smoothwindow, 3);
end
