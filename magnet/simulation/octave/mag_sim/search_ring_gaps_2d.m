function searchResult = search_ring_gaps_2d( ...
        Rc, N, d, a, L, Br)

    %% ===================================================================
    %% Fast numerical settings for exploratory optimization
    %% ===================================================================

    nU = 3;
    nV = 3;
    nZ = 7;

    fovRadius = 25e-3;
    fovHalfLength = 25e-3;

    % Coarse grid is intentional. Refine only the best candidates later.
    gridStep = 5e-3;

    minimumMeanField = 65e-3;

    %% ===================================================================
    %% Candidate gaps
    %% ===================================================================

    % centralGapValues = ...
    %    [0, 2, 5, 10, 15, 20] * 1e-3;

    centralGapValues = [15, 16, 17 ] * 1e-3;
    middleGapValues = [ 10, 11, 12, 13, 14 ] * 1e-3;
    #outerGapValues = ...
    #    [0, 2, 5, 10, 15, 20] * 1e-3;
    outerGapValues = ...
        [0, 1  ] * 1e-3;

    % numberTests = ...
    %    length(centralGapValues) ...
    %    * length(outerGapValues);
    numberTests =  length(middleGapValues) * length(centralGapValues) * length(outerGapValues);

    results = repmat(struct(), numberTests, 1);

    testIndex = 0;

    printf("\n");
    printf("============================================================\n");
    printf("COARSE TWO-PARAMETER RING-GAP SEARCH\n");
    printf("============================================================\n");
    printf("Tests: %d\n", numberTests);
    printf("FOV: diameter %.1f mm, length %.1f mm\n", ...
           2*fovRadius*1e3, ...
           2*fovHalfLength*1e3);
    printf("Grid step: %.1f mm\n\n", gridStep*1e3);

    for i1 = 1:length(centralGapValues)

       for i4 = 1:length(outerGapValues)
        for i3 = 1:length(middleGapValues)
            testIndex = testIndex + 1;

            g1 = centralGapValues(i1);
            g2 = middleGapValues(i3);
            g3 = 3/1000;
            g4 = outerGapValues(i4);
            % g4 = 8/1000;

            gaps = [g1, g2, g3, g4];

            printf( ...
                "[%3d/%3d] gaps = [%5.1f %5.1f %5.1f %5.1f] mm ... ", ...
                testIndex, numberTests, ...
                gaps(1)*1e3, gaps(2)*1e3, ...
                gaps(3)*1e3, gaps(4)*1e3);

            tic;

            result = evaluate_ring_geometry( ...
                Rc, N, d, a, L, Br, ...
                gaps, ...
                nU, nV, nZ, ...
                fovRadius, ...
                fovHalfLength, ...
                gridStep, ...
                minimumMeanField);

            elapsedTime = toc;

            results(testIndex) = result;

            printf( ...
                "B = %7.3f mT, Hpp = %8.1f ppm, J = %10.1f, %.1f s\n", ...
                result.statsMagnitude.mean*1e3, ...
                result.statsMagnitude.peakToPeakPpm, ...
                result.objective, ...
                elapsedTime);

        endfor
      endfor
   endfor

    %% ===================================================================
    %% Sort by objective
    %% ===================================================================

    objectives = zeros(numberTests, 1);

    for k = 1:numberTests
        objectives(k) = results(k).objective;
    endfor

    [~, order] = sort(objectives);

    results = results(order);

    %% ===================================================================
    %% Display best candidates
    %% ===================================================================

    numberToPrint = min(10, numberTests);

    printf("\n");
    printf("============================================================\n");
    printf("BEST CANDIDATES\n");
    printf("============================================================\n");

    for rank = 1:numberToPrint

        r = results(rank);

        printf("\nRank %d\n", rank);

        printf("  gaps [g1 g2 g3 g4]: ");
        printf("%6.2f ", r.gaps*1e3);
        printf("mm\n");

        printf("  ring centres:       ");
        printf("%7.2f ", r.Z0*1e3);
        printf("mm\n");

        printf("  centre field:       %10.4f mT\n", ...
               r.Bcentre*1e3);

        printf("  mean FOV field:     %10.4f mT\n", ...
               r.statsMagnitude.mean*1e3);

        printf("  peak-to-peak:       %10.1f ppm\n", ...
               r.statsMagnitude.peakToPeakPpm);

        printf("  standard deviation: %10.1f ppm\n", ...
               r.statsMagnitude.standardDeviationPpm);

        printf("  maximum Bperp:      %10.1f ppm\n", ...
               r.maximumPerpendicularPpm);

        printf("  objective:          %10.1f\n", ...
               r.objective);

    endfor

    searchResult.results = results;
    searchResult.best = results(1);

    save("ring_gap_search_2d.mat", "searchResult");

    printf("\nSaved to ring_gap_search_2d.mat\n");

endfunction
