function [M, xaxis, ind_alignments] = simplePETH(eeg, alignments, sF, time_before_sec, time_after_sec, ind_alignments)
%[M, xaxis, ind_alignments] = simplePETH(eeg, alignments, sF, time_before_sec, time_after_sec, ind_alignments)
%
%scowen's PETH_EEG was taking too long, decided to make a simplification.
%This version has two advantages: 1) it can output, or input, indices to the eeg
%vector (helpful in cases in which we want to re-run the PETH with
%different filters), and 2) the binary search is done in chunks, which
%makes it much much faster.
%
% nei 3/10


%sP = mean(diff(eeg(:,1)));
%if sP > 0.000625 | sP < 0.0004878
%    sP = median(diff(eeg(:,1))); %hopefully will help avoid eegskips--better double check
%end

sP = 1/sF;

if time_before_sec < 0
    time_before_sec = time_before_sec * -1;
end
block30s = round(30/sP);
%ind_before = ceil(time_before_sec/sP);
%ind_after = ceil(time_after_sec/sP);
%points_in_window = round(sFreq*(time_before_sec + time_after_sec)) + 1;
points_pre = round(time_before_sec/sP);
points_post = round(time_after_sec/sP);
xaxis = linspace(-1*time_before_sec, time_after_sec, points_pre + points_post + 1);
eeg = double(eeg);  %necessary for 64 bit
alignments = double(alignments); %necessary for 64 bit
%alignments_first = alignments - time_before_sec;

if max(isnan(eeg(:,1))) || max(isnan(alignments)) || max(isinf(eeg(:,1))) || max(isinf(alignments))
    error('nans not accepted')
end

M = nan*ones(length(alignments), length(xaxis));
if nargin < 6 %This "if" statement is present for the exceptional case that 
                %the binsearch has already been performed by a calling function
    ind_alignments = recursive_binsearch(alignments, eeg(:,1), block30s); 
elseif isempty(ind_alignments)
    ind_alignments = recursive_binsearch(alignments, eeg(:,1), block30s); 
end

for i = 1:length(ind_alignments)
    if ~isnan(ind_alignments(i)) && ind_alignments(i) > points_pre && (length(eeg) > (ind_alignments(i) + points_post) ) 
        M(i,:) = eeg(ind_alignments(i)-points_pre:ind_alignments(i)+points_post, 2)';
    end
end
    