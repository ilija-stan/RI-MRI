function stats = field_homogeneity(B, mask)

    values = B(mask);

    values = values(isfinite(values));

    if isempty(values)
        error("The homogeneity ROI contains no valid field values.");
    endif

    stats.numberPoints = length(values);

    stats.mean = mean(values);
    stats.minimum = min(values);
    stats.maximum = max(values);
    stats.std = std(values);

    stats.peakToPeak = stats.maximum - stats.minimum;

    deviations = values - stats.mean;

    stats.maximumAbsoluteDeviation = max(abs(deviations));

    stats.peakToPeakPpm = ...
        stats.peakToPeak / abs(stats.mean) * 1e6;

    stats.maximumAbsolutePpm = ...
        stats.maximumAbsoluteDeviation / abs(stats.mean) * 1e6;

    stats.standardDeviationPpm = ...
        stats.std / abs(stats.mean) * 1e6;

endfunction
