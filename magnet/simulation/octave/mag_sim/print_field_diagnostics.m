function print_field_diagnostics(diagnostics)

    printf("\n");
    printf("============================================================\n");
    printf("FIELD GEOMETRY DIAGNOSTICS\n");
    printf("============================================================\n");

    print_line_result("X centre line: B(x,0,0)", diagnostics.lineX);
    print_line_result("Y centre line: B(0,y,0)", diagnostics.lineY);
    print_line_result("Z centre line: B(0,0,z)", diagnostics.lineZ);

    print_plane_result("Central XY disk", diagnostics.planeXY);
    print_plane_result("Central XZ plane", diagnostics.planeXZ);
    print_plane_result("Central YZ plane", diagnostics.planeYZ);

    printf("\n");
    printf("------------------------------------------------------------\n");
    printf("Full cylindrical 3D FOV\n");
    printf("------------------------------------------------------------\n");

    printf("Radius:       %.1f mm\n", ...
           diagnostics.volume.radius * 1e3);

    printf("Total length: %.1f mm\n", ...
           diagnostics.volume.halfLength * 2e3);

    printf("\n|B| homogeneity:\n");
    print_homogeneity(diagnostics.volume.statsMagnitude);

    printf("\nBparallel homogeneity:\n");
    print_homogeneity(diagnostics.volume.statsParallel);

    printf("\nMaximum perpendicular field: %.3f ppm\n", ...
           diagnostics.volume.maxPerpendicularPpm);

    %% Identify dominant centre-line direction

    ppmX = diagnostics.lineX.statsParallel.peakToPeakPpm;
    ppmY = diagnostics.lineY.statsParallel.peakToPeakPpm;
    ppmZ = diagnostics.lineZ.statsParallel.peakToPeakPpm;

    ppmValues = [ppmX, ppmY, ppmZ];

    [largestPpm, index] = max(ppmValues);

    axisNames = {"X", "Y", "Z"};

    printf("\n");
    printf("------------------------------------------------------------\n");
    printf("Dominant centre-line variation: %s axis\n", ...
           axisNames{index});

    printf("Peak-to-peak centre-line variation: %.1f ppm\n", ...
           largestPpm);

    printf("X line: %.1f ppm\n", ppmX);
    printf("Y line: %.1f ppm\n", ppmY);
    printf("Z line: %.1f ppm\n", ppmZ);

    printf("============================================================\n");

    printf("\nLocations of 3D extrema:\n");

printf("Minimum |B|: %.6f mT at [%+.1f, %+.1f, %+.1f] mm\n", ...
       diagnostics.volume.minimumMagnitude * 1e3, ...
       diagnostics.volume.minimumPosition(1) * 1e3, ...
       diagnostics.volume.minimumPosition(2) * 1e3, ...
       diagnostics.volume.minimumPosition(3) * 1e3);

printf("Maximum |B|: %.6f mT at [%+.1f, %+.1f, %+.1f] mm\n", ...
       diagnostics.volume.maximumMagnitude * 1e3, ...
       diagnostics.volume.maximumPosition(1) * 1e3, ...
       diagnostics.volume.maximumPosition(2) * 1e3, ...
       diagnostics.volume.maximumPosition(3) * 1e3);

printf("Maximum Bperp: %.6f mT at [%+.1f, %+.1f, %+.1f] mm\n", ...
       diagnostics.volume.maximumPerpendicular * 1e3, ...
       diagnostics.volume.maximumPerpendicularPosition(1) * 1e3, ...
       diagnostics.volume.maximumPerpendicularPosition(2) * 1e3, ...
       diagnostics.volume.maximumPerpendicularPosition(3) * 1e3);

endfunction


function print_line_result(titleText, line)

    printf("\n");
    printf("------------------------------------------------------------\n");
    printf("%s\n", titleText);
    printf("ROI: +/- %.1f mm\n", line.roiHalfWidth * 1e3);
    printf("------------------------------------------------------------\n");

    printf("|B|:\n");
    print_homogeneity(line.statsMagnitude);

    printf("\nBparallel:\n");
    print_homogeneity(line.statsParallel);

    printf("\nMaximum perpendicular field: %.3f ppm\n", ...
           line.maxPerpendicularPpm);

endfunction


function print_plane_result(titleText, plane)

    printf("\n");
    printf("------------------------------------------------------------\n");
    printf("%s\n", titleText);
    printf("------------------------------------------------------------\n");

    printf("|B|:\n");
    print_homogeneity(plane.statsMagnitude);

    printf("\nBparallel:\n");
    print_homogeneity(plane.statsParallel);

    printf("\nMaximum perpendicular field: %.3f ppm\n", ...
           plane.maxPerpendicularPpm);

endfunction
