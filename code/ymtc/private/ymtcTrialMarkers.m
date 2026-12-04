function [cueIdx, stimIdx] = ymtcTrialMarkers(event, time_ms)
% Pair stimuli within validated cue blocks without compacting trial IDs.
event = string(event(:));
time_ms = time_ms(:);
cueIdx = find(event == "CueStart");
stimuli = find(event == "StimuliStart");
if isempty(cueIdx) && isempty(stimuli)
    stimIdx = zeros(0, 1);
    return
end

run = cumsum(event == "BurnInStart");
nRuns = run(end);
cueRuns = run(cueIdx);
if nRuns < 1 || nRuns > 4 || any(cueRuns == 0) || ...
        any(arrayfun(@(r) nnz(cueRuns == r), 1:nRuns) ~= 21)
    error('YMTC:InvalidRunLayout', ...
        'Expected one to four BurnInStart runs with exactly 21 CueStart markers each.');
end

stimIdx = NaN(size(cueIdx));
blockEnd = [cueIdx(2:end); numel(event) + 1];
for trial = 1:numel(cueIdx)
    cue = cueIdx(trial);
    inBlock = stimuli(stimuli > cue & stimuli < blockEnd(trial) & run(stimuli) == run(cue));
    if numel(inBlock) > 1
        error('YMTC:AmbiguousStimulus', 'Trial %d has multiple StimuliStart markers.', trial);
    end
    if ~isempty(inBlock)
        if ~(isfinite(time_ms(cue)) && isfinite(time_ms(inBlock)) && time_ms(inBlock) > time_ms(cue))
            error('YMTC:InvalidStimulusTime', 'Trial %d has invalid cue or stimulus timing.', trial);
        end
        stimIdx(trial) = inBlock;
    end
end
if nnz(~isnan(stimIdx)) ~= numel(stimuli)
    error('YMTC:UnpairedStimulus', 'A StimuliStart is outside its run and cue block.');
end
end
