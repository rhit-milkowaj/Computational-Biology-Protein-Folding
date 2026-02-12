%% Main Plot Function
% Plots both BPrime and B2Prime

function [xEnd, yEnd, numPairs] = plot_Seq(BPrime, B2Prime, blockTagPrime, blockTag2Prime, xStart, yStart)

figure; hold on; axis equal; axis off;

% Plot points
[xMid, yMid, blackBPrime] = plotOne(BPrime, blockTagPrime, xStart, yStart, "BPrime");   % Plot B'
[xEnd, yEnd, blackB2Prime] = plotOne(B2Prime, blockTag2Prime, xMid, yMid-1, "B2Prime");   % Plot B''

% Plot green lines
connectLine = plot([xMid xMid], [yMid yMid-1], 'g-', 'LineWidth', 1.5);   % Plot connective line
uistack(connectLine,'bottom');

% Find number of pairs 
xTop = blackBPrime(blackBPrime(:,2)==0, 1);
xBot = blackB2Prime(blackB2Prime(:,2)==-1, 1);
numPairs = intersect(unique(xTop), unique(xBot));

% Remove pair if on furthest right index
allX = [blackBPrime(:,1); blackB2Prime(:,1)];
xMax = max(allX);
numPairs(numPairs == xMax) = [];   % Remove rightmost column
numPairs = numel(numPairs);

title(sprintf('Number of Pairs = %d', numPairs));
close
end

%% Plot One
function [xEnd, yEnd, blackXY] = plotOne(B, blockTags, xStart, yStart, primeType)

s = B(:).';
tags = blockTags(:).';
n = length(s);

xPos = xStart;
yPos = yStart;
xTrace = xPos;
yTrace = yPos;
lastDx = 0;
lastDy = 0;

seqIdx = 1;
blackXY = [];

% Settings based on B prime type (BPrime or B2Prime)
if primeType == "BPrime"   % y-face, on top
    letterNonFace = 'x';
    letterFace = 'y';
    onFace = 0;
    xMove = +1;   % Positive x-direction change
    yMove = +1;   % Positive y-direction change
    yMoveToFace = -1;   % Get back to face
elseif primeType == "B2Prime"   % x-face, on bottom
    letterNonFace = 'y';
    letterFace = 'x';
    onFace = -1;
    xMove = -1;   % Positive x-direction change
    yMove = -1;   % Positive y-direction change
    yMoveToFace = +1;   % Get back to face
end

% Helper function: Plot
    function stepAndPlot(dx, dy, bit)
        xPos = xPos + dx;
        yPos = yPos + dy;

        lastDx = dx;
        lastDy = dy;

        if bit == 1
            plot(xPos,yPos,'ko','MarkerFaceColor','k','MarkerSize',7);
            blackXY(end+1,:) = [xPos, yPos];
        else
            plot(xPos,yPos,'ko','MarkerSize',7);
        end

        xTrace(end+1) = xPos;
        yTrace(end+1) = yPos;
        seqIdx = seqIdx + 1;
    end

% Plot first point 
if s(1) == 1   % If black dot
    plot(xPos,yPos,'ko','MarkerFaceColor','k','MarkerSize',7);
    blackXY(end+1,:) = [xPos, yPos];
else
    plot(xPos,yPos,'ko','MarkerSize',7);
end

while seqIdx < n
    if tags(seqIdx+1) ~= letterFace
        caseID = 1;   % CASE 1: outside face block
    elseif s(seqIdx+1) == 1
        caseID = 2;   % CASE 2: inside face block, next is 1
    else
        caseID = 3;   % CASE 3: inside face block, next is 0-run
    end

    switch caseID

        % CASE 1: Inside non-face block
        case 1
            if tags(seqIdx+1) == 'z'   % Starts with z
                bL = countBlockLength(tags, seqIdx+1, 'z');
                bL = bL + countBlockLength(tags, seqIdx+1+bL, letterNonFace);   % Build zy case (has to be zy or zx)
                
                if (seqIdx+1+bL)<=n && tags(seqIdx+1+bL) == 'z'   % Check for zyz
                    bL = bL + countBlockLength(tags, seqIdx+1+bL, 'z');
                end
            end

            if tags(seqIdx+1) == letterNonFace   % Starts with letter non face (y)
                bL = countBlockLength(tags, seqIdx+1, letterNonFace);
               
                if (seqIdx+1+bL)<=n && tags(seqIdx+1+bL) == 'z'   % Check for yz
                    bL = bL + countBlockLength(tags, seqIdx+1+bL, 'z');
                end
            end

            if bL == 1   % If length of non-face block is only 1
                stepAndPlot(xMove, 0, s(seqIdx+1));
                continue
            end

            if bL == 3   % If block length is 3
                stepAndPlot(xMove, 0, s(seqIdx+1));
                if yPos == onFace   % If on face
                    stepAndPlot(0, yMove, s(seqIdx+1));
                else   % If not on face 
                    stepAndPlot(0, -yMove, s(seqIdx+1));
                end
                stepAndPlot(xMove, 0, s(seqIdx+1));
                continue
            end

            h = (bL-1)/2;

            if lastDy ~= 0   % If last change was yDir, change xDir first
                stepAndPlot(xMove, 0, s(seqIdx+1));
                for t = 1:h
                    stepAndPlot(0, yMove, s(seqIdx+1));
                end
                stepAndPlot(xMove, 0, s(seqIdx+1));
                for t = 1:h-1
                    stepAndPlot(0, -yMove, s(seqIdx+1));
                end

            else   % If last change was xDir, change yDir first
                for t = 1:h
                    stepAndPlot(0, yMove, s(seqIdx+1));
                end
                stepAndPlot(xMove, 0, s(seqIdx+1));
                for t = 1:h
                    stepAndPlot(0, -yMove, s(seqIdx+1));
                end
            end

        % CASE 2: Inside face block, next is 1
        case 2 
            if yPos == onFace
                stepAndPlot(xMove, 0, 1);
            else
                stepAndPlot(0, yMoveToFace, 1);
            end


        % CASE 3: Inside face block, next is 0-run
        case 3 
            numZeros = countZeros(s, seqIdx+1);

            if mod(numZeros,2) == 0   % If number of zeros is even
                h = numZeros/2;

                if lastDy ~= 0
                    stepAndPlot(xMove, 0, 0);
                    remZeros = numZeros - 1;
                    h = remZeros/2;
                else
                    remZeros = numZeros;
                end

                if remZeros ~= numZeros   % remZeros is odd
                    h = (remZeros - 1)/2;

                    for t = 1:h
                        stepAndPlot(0, yMove, 0);
                    end
                    stepAndPlot(xMove, 0, 0);
                    for t = 1:h
                        stepAndPlot(0, -yMove, 0);
                    end
                    stepAndPlot(xMove, 0, 0);   % Final right

                else   % remZeros is even
                    for t = 1:h
                        stepAndPlot(0, yMove, 0);
                    end
                    stepAndPlot(xMove, 0, 0);
                    for t = 1:(h-1)
                        stepAndPlot(0, -yMove, 0);
                    end
                end

            elseif mod(numZeros,2) == 1   % If number of zeros is odd
                h = (numZeros - 1)/2;
                stepAndPlot(xMove, 0, 0);

                if numZeros > 2
                    for t = 1:h
                        stepAndPlot(0, yMove, 0);
                    end
                    stepAndPlot(xMove, 0, 0);
                    for t = 1:h-1
                        stepAndPlot(0, -yMove, 0);
                    end
                end
            end
    end

    xEnd = xPos;
    yEnd = yPos;

    hLine = plot(xTrace, yTrace, 'g-', 'LineWidth', 1.5);
    uistack(hLine, 'bottom');

end

hLine = plot(xTrace, yTrace, 'g-', 'LineWidth', 1.5);
uistack(hLine, 'bottom');

end

