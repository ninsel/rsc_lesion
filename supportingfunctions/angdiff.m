function delta = angdiff(x, y)
%This function is for internal use only. It may be removed in the future.

%ANGDIFF Find difference between two angles
%
%   DTHETA = angdiff(THETA1, THETA2) computes difference between angles
%   THETA1 and THETA2 and returns the difference DTHETA within the interval
%   [-pi pi]. Positive, odd multiples of pi map to pi and negative, odd
%   multiples of pi map to -pi.

% Copyright 2014-2023 The MathWorks, Inc.

%#codegen


    if nargin == 1
        % Single input means that x should be a numeric vector
        % Syntax: ANGDIFF(X)

        % Calculate difference
        d = diff(x);
    else
        % There are two inputs
        % Syntax: ANGDIFF(X,Y)

        d = y - x;
    end

    % Make sure the output is in the [-pi,pi) range
    delta = wrapToPi(d);

end

function thetaWrap = wrapTo2Pi(theta)
%This function is for internal use only. It may be removed in the future.

%wrapTo2Pi Wrap angle in radians to interval [0 2*pi]
%
%   THETAWRAP = wrapTo2Pi(THETA) wraps angles in THETA to the interval
%   [0 2*pi]. Positive multiples of 2*pi map to 2*pi and negative
%   multiples of 2*pi map to 0.

% Copyright 2015-2023 The MathWorks, Inc.

%#codegen

    twoPiVal = cast(2*pi,'like',theta);

    % Check if inputs are positive
    pos = (theta > 0);

    % Wrap to 2*pi
    thetaWrap = mod(theta, twoPiVal);

    % Make sure that positive multiples of 2*pi map to 2*pi
    thetaWrap((thetaWrap == 0) & pos) = twoPiVal;

end
