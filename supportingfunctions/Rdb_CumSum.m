function cumsumbehav = Rdb_CumSum2(rdb_rr, bevec, ind, combinedegus)
% cumsum = Rdb_CumSum(rdb_rr, bevec, combinedegus)
%
% creates the cumulative sum matrices fore each session
% Inputs: 
%   rdb_rr is main database struct created with ReunionDatabase
%   bevec is the set of behaviors to look for
%   combinedegus is 1 if summing across both degus (cumsum), 0 if not (cumsumID)
%
%  Currently not designed to consider different types of agonistic (e.g.,
%  -1.7, -1.5 are all classified as "agonistic")
%
%
% nei 7/21
%

if nargin < 4
    combinedegus = 0;
end

if nargin < 3
    ind = length(rdb_rr.degunum)

if nargin < 2
    bevec = [-1 1 2 3 5];
end

if combinedegus == 1
    numbehaves = length(bevec);
    numanimals = 1;
else
    numbehaves = length(bevec)*2;
    numanimals = 2; %THIS MEANS WE CAN"T APPLY IT TO 3-ANIMAL DATASETS
end    

    
    
cumsumbehav = zeros(length(rdb_rr.paircode), 601, numbehaves);
%cumsumbehav_ht = nan(length(rdb_rr.paircode),1);



for k = 1:length(rdb_rr.paircode)
    curind = k;
    a_ind = find(abs(rdb_rr.be_identcode(:,curind)) > 0 &  ismember(rdb_rr.be_identcode(:,curind), bevec));
    if ~isempty(a_ind) % are we sure we don't want to start with zeros? Probably good to leave-out the no-interaction sessions
                be_time = rdb_rr.be_start_end(:,2,curind)-rdb_rr.be_start_end(:,1,curind);
                be_zeros = zeros(size(be_time));
                timeandzeros = [be_zeros be_time];
        for i = 1:length(bevec)   
            for j = 1:numanimals
                if numanimals == 1
                    aa_ind = find(fix(rdb_rr.be_identcode(:,curind)) == bevec(i)) ;
                else
                  	if bevec(i) == 3 %face-to-face is combined
                      	aa_ind = find(fix(rdb_rr.be_identcode(:,curind)) == bevec(i)) ; 
                        if j == 2
                            continue
                        end
                    else         
                        aa_ind = find(rdb_rr.be_who(:,j,curind)==1 & fix(rdb_rr.be_identcode(:,curind)) == bevec(i)) ;
                    end
                end
                if ~isempty(aa_ind)
                    data_a = reshape(timeandzeros(aa_ind,:)', 1, length(aa_ind)*2);
                    time_a = reshape(rdb_rr.be_start_end(aa_ind, :,curind)'-rdb_rr.sessionstart_end(curind,1), 1, length(aa_ind)*2);
            
                    data_a = [0 cumsum(data_a) max(cumsum(data_a))];
                    time_a = [0 time_a 2000];
                    indnan = find(~isnan(time_a));
                	data_a = data_a(indnan);
                 	time_a = time_a(indnan);
                        
                 	t = timeseries(data_a, time_a);
                 	rt = resample(t, [0:2:1200]);
                  	vrt = squeeze(rt.Data)';
        
                    cumsumbehav(k,:,i+(j-1)*length(bevec)) = vrt;
                    
                end
            end
        end       
    end
end

if numanimals == 2 & bevec(4) == 3
    cumsumbehav = cumsumbehav(:,:,[1:3 5:8 10 4]); %reshuffle so that F-F is at the end
end