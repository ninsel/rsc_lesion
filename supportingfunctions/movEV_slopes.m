function [slopes, touchind, decelind, highestRvel, approachind, closesttouch] = movEV_slopes(distEV, RvelEV, timevec)
%  [slopes, touchind, decelind, highestRvel, rvel_at_touch] = movEV_slopes(distEV, rvelEV, timevec)
%
% Computes valuable movement statistics around events
%
% INPUTS: distEV, rvelEV -- a cell array of the PETHs (event triggered movement averages)
%   of distance and relative velocity (currently, relative velocity is
%   signed)
%
% OUTPUTS: 
%   slopes -- cell array of all slopes for each event
%   touchind -- cell array of index at which relative velicity is minimal
%   timevec(optional) -- a vector describing the time x-axis
%
% IMPORTANT: unclear whether better to align by the zero-crossing of
% relative velocity or closest touch. Empirically, relative velocity seems
% to be a slightly better route (but whether slowest movement or zero
% crossing remains unclear)
%
% nei 6/2025
%

if nargin < 3
    timevec = linspace(-1*5,5,size(distEV{1},2)); % 601 element vector from -5 to 5
end
    
middle500 = find(abs(timevec) <= .5);
minus2 = find(timevec >= -3 & timevec <= -0.100);

closesttouch = cell(size(distEV,1),1);
ct = cell(size(distEV,1),1);
touchind = cell(size(distEV,1),1);
rvel_at_touch = cell(size(distEV,1),1);
highestRvel = cell(size(distEV,1),1);
slopes = cell(size(distEV,1),1);
decelind = cell(size(distEV,1),1);
approachind = cell(size(distEV,1),1);
peakdist = cell(size(distEV,1),1);

for i = 1:length(distEV)
    if ~isempty(distEV{i})
       dpeth = distEV{i};
       rpeth = RvelEV{i};
       [ct{i}, touchind{i}] = min(diff(abs(rpeth(:,middle500)'))); 
       closesttouch{i} = min(dpeth(:,middle500)');
%       touchind{i} = 300*ones(1, size(rpeth,1)); % FOR TESTING ONLY!
        ct{i} = ct{i}';
       closesttouch{i} = closesttouch{i}';
            touchind{i} = touchind{i}' + middle500(1) - 1;        
    end
    if ~isempty(RvelEV{i})
        rpeth = RvelEV{i};        

        [highestRvel{i} decelind{i}] = max(rpeth(:,minus2)'); 
        decelind{i} = decelind{i}' + minus2(1) - 1;       
        highestRvel{i} = highestRvel{i}';
        for j = 1:height(dpeth)
            [peaks, peakinds] = findpeaks(dpeth(j,:));
            peakinds = peakinds(ismember(peakinds, minus2));

             if ~isempty(peakinds)
                approachind{i}(j) = peakinds(end);
                peakdist{i}(j) = dpeth(j,peakinds(end));
            else % if no peak (suggesting start of approach) we will treat the last acceleration as approach
                approachind{i}(j) = decelind{i}(j);
                peakdist{i}(j) = dpeth(j,decelind{i}(j));
                fprintf('%d, %d N', i,j)
            end
        end
        approachind{i} = approachind{i}';
        peakdist{i} = peakdist{i}';


        for j = 1:size(touchind{i})
            rvel_at_touch{i}(j) = rpeth(j,touchind{i}(j));
        end
        rvel_at_touch{i} = rvel_at_touch{i}';
    end    

    slopes{i} = (peakdist{i} - ct{i})./(approachind{i} - touchind{i});

 

end