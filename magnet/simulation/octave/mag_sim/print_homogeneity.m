function print_homogeneity(stats)

    printf("  Number of points:           %d\n", ...
           stats.numberPoints);

    printf("  Mean field:                 %12.6f mT\n", ...
           stats.mean*1e3);

    printf("  Minimum field:              %12.6f mT\n", ...
           stats.minimum*1e3);

    printf("  Maximum field:              %12.6f mT\n", ...
           stats.maximum*1e3);

    printf("  Peak-to-peak variation:     %12.6f mT\n", ...
           stats.peakToPeak*1e3);

    printf("  Peak-to-peak homogeneity:   %12.1f ppm\n", ...
           stats.peakToPeakPpm);

    printf("  Maximum deviation:          +/- %9.1f ppm\n", ...
           stats.maximumAbsolutePpm);

    printf("  Standard deviation:         %12.1f ppm\n", ...
           stats.standardDeviationPpm);

endfunction
