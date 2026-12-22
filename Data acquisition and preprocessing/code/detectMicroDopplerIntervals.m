function [colsToMark, intervalLabels, centerLines] = detectMicroDopplerIntervals( ...
    microDoppler, initialConsecutive, extensionWindow, skipAfterEnd, maxIntervalLength, applyAdjustment)
%DETECTMICRODOPPLERINTERVALS Micro-Doppler quiescent-interval gesture segmentation.
%
%   Detects static pauses (zero-Doppler silent intervals) between consecutive
%   gesture repetitions in a 2D CA-CFAR micro-Doppler sequence, applies
%   optional asymmetric-stroke boundary refinement, and runs a two-stage
%   gap-recovery search (midpoint-neighborhood filling + relaxed supplementary
%   scanning) to prevent adjacent gestures from being merged.
%
%   Inputs:
%     microDoppler       - [128, numFrames] denoised micro-Doppler sequence
%     initialConsecutive - Minimum consecutive quiet frames to seed a pause (default: 4)
%     extensionWindow    - Look-ahead window to extend a quiet pause (default: 3)
%     skipAfterEnd       - Minimum frames skipped after a detected pause (default: 12)
%     maxIntervalLength  - Maximum quiet pause length in frames (default: 10)
%     applyAdjustment    - Boolean enabling asymmetric low-Doppler boundary refinement

    [rows, cols] = size(microDoppler);
    if nargin < 6, applyAdjustment    = false; end
    if nargin < 5, maxIntervalLength  = 10;    end
    if nargin < 4, skipAfterEnd       = 12;    end
    if nargin < 3, extensionWindow    = 3;     end
    if nargin < 2, initialConsecutive = 4;     end

    colsToMark     = zeros(1, cols);
    currentLabel   = 0;
    intervalLabels = [];

    % --- Primary quiescent-interval scan ---
    col = 1;
    while col <= cols - initialConsecutive + 1
        if isConsecutive(col, initialConsecutive) && all(colsToMark(col : col + initialConsecutive - 1) == 0)
            currentLabel = currentLabel + 1;
            startCol     = col;
            endCol       = col + initialConsecutive - 1;
            colsToMark(startCol:endCol) = currentLabel;

            searchPtr       = endCol + 1;
            remainingSearch = extensionWindow;
            hasFluctuation  = false;

            while searchPtr <= cols && remainingSearch > 0 && (endCol - startCol + 1) < maxIntervalLength
                if isSingleValid(searchPtr)
                    colsToMark(searchPtr) = currentLabel;
                    endCol                = searchPtr;
                    remainingSearch       = extensionWindow;
                else
                    if isFluctuation(searchPtr)
                        hasFluctuation = true;
                        break;
                    else
                        remainingSearch = remainingSearch - 1;
                    end
                end
                searchPtr = searchPtr + 1;
            end

            if hasFluctuation
                endCol = searchPtr - 1;
                colsToMark(startCol:endCol) = currentLabel;
            end

            endCol = min(endCol, startCol + maxIntervalLength - 1);

            if applyAdjustment
                [startCol, endCol] = adjustInterval(startCol, endCol);
                colsToMark(startCol:endCol) = currentLabel;
            end

            intervalLabels(currentLabel, :) = [startCol, endCol]; %#ok<AGROW>
            col = endCol + skipAfterEnd;
        else
            col = col + 1;
        end
    end

    % Initial boundary centerlines
    centerLines = computeCenterLines(intervalLabels);

    % Stage-1 gap recovery: midpoint-neighborhood search for gaps > 35 frames
    centerLines = fillLargeGaps(centerLines, microDoppler);

    % Stage-2 gap recovery: relaxed-criterion scan when <= 9 boundaries found
    if length(centerLines) <= 9
        centerLines = supplementaryDetection(centerLines, microDoppler, cols);
    end

    % ======================== Nested Helper Functions ========================

    function result = isConsecutive(startC, requiredLen)
        result = true;
        for k = 0 : requiredLen - 1
            if (startC + k) > cols || ~isSingleValid(startC + k)
                result = false;
                break;
            end
        end
    end

    function result = isSingleValid(c)
        if c > cols
            result = false;
            return;
        end
        currentCol = microDoppler(:, c);
        guardRows  = [62, 68];
        result     = all(currentCol(guardRows) == 0) && any(currentCol(63:67) ~= 0);
    end

    function result = isFluctuation(c)
        if c > cols
            result = false;
            return;
        end
        currentCol = microDoppler(:, c);
        outerRows  = [1:60, 70:rows];
        result     = any(currentCol(outerRows) ~= 0);
    end

    function centers = computeCenterLines(intervals)
        if isempty(intervals)
            centers = [];
        else
            centers = mean(intervals, 2)';
        end
    end

    function filledCenters = fillLargeGaps(centers, data)
        filledCenters = centers(:)';
        i = 1;
        [~, totalC] = size(data);

        while i < length(filledCenters)
            gap = filledCenters(i + 1) - filledCenters(i);
            if gap > 35
                midPoint    = round((filledCenters(i) + filledCenters(i + 1)) / 2);
                searchRange = max(1, midPoint - 7) : min(totalC, midPoint + 7);
                for j = 1 : length(searchRange) - 1
                    if isSingleValid(searchRange(j)) && isSingleValid(searchRange(j + 1))
                        newCenter     = mean([searchRange(j), searchRange(j + 1)]);
                        filledCenters = [filledCenters(1:i), newCenter, filledCenters(i+1:end)];
                        break;
                    end
                end
            end
            i = i + 1;
        end
    end

    function [newStart, newEnd] = adjustInterval(originalStart, originalEnd)
        newStart      = originalStart;
        newEnd        = originalEnd;
        leftBound     = max(1, originalStart - 8);
        analysisRange = leftBound : originalStart - 1;
        if isempty(analysisRange)
            return;
        end

        area1 = sum(microDoppler(55:62, analysisRange), 'all');
        area2 = sum(microDoppler(68:75, analysisRange), 'all');

        if (area1 - area2) > 0
            foundCol = -1;
            for c = fliplr(analysisRange)
                if isSingleValid(c)
                    foundCol = c;
                    break;
                end
            end
            if foundCol > 0
                originalWidth = originalEnd - originalStart + 1;
                newEnd        = foundCol;
                newStart      = max(1, newEnd - originalWidth + 1);
            end
        end
    end

    function newCenters = supplementaryDetection(originalCenters, data, totalCols)
        newCenters       = originalCenters(:)';
        scanGapThreshold = 35;
        minInterval      = 15;
        extendedCenters  = [0, newCenters, totalCols];

        i = 1;
        while i < length(extendedCenters)
            leftBound  = extendedCenters(i);
            rightBound = extendedCenters(i + 1);
            currentGap = rightBound - leftBound;

            if currentGap >= scanGapThreshold
                scanStart = max(1, floor(leftBound) + minInterval);
                scanEnd   = min(totalCols, ceil(rightBound) - minInterval);

                if leftBound == 0
                    scanStart = 1;
                    scanEnd   = min(scanEnd, ceil(rightBound) - 1);
                end
                if rightBound == totalCols + 1
                    scanEnd   = totalCols;
                    scanStart = max(scanStart, floor(leftBound) + 1);
                end

                candidateCenters = [];
                lastFound        = -inf;
                for c = scanStart : scanEnd
                    if (c - lastFound) < minInterval
                        continue;
                    end
                    if c + 3 > totalCols
                        break;
                    end
                    colCheck1 = all(data([60, 70], c) == 0);
                    colCheck2 = all(data([60, 70], c + 1) == 0);
                    colCheck3 = all(data([60, 70], c + 3) == 0);
                    if colCheck1 && colCheck2 && colCheck3
                        newCenter        = mean([c, c + 1]);
                        candidateCenters = [candidateCenters, newCenter]; %#ok<AGROW>
                        lastFound        = newCenter;
                    end
                end

                if ~isempty(candidateCenters)
                    newCenters = sort([newCenters, candidateCenters]);
                end
            end
            i = i + 1;
        end

        newCenters = newCenters(newCenters >= 1 & newCenters <= totalCols);
        newCenters = sort(unique(round(newCenters, 1)));
    end
end
