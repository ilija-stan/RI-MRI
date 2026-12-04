function result = evaluate_ring_geometry( ...
        Rc, N, d, a, L, Br, ...
        gaps, ...
        nU, nV, nZ, ...
        fovRadius, ...
        fovHalfLength, ...
        gridStep, ...
        minimumMeanField)

    %% -------------------------------------------------------------------
    %% Build geometry
    %% -------------------------------------------------------------------

    Z0 = ring_positions_from_gaps(L, gaps);

    magnets = create_multiring( ...
        Rc, N, d, a, L, Br, Z0);

    dipoles = create_dipoles( ...
        magnets, nU, nV, nZ);

    %% -------------------------------------------------------------------
    %% Calculate central field and its direction
    %% -------------------------------------------------------------------

    [Bx0, By0, Bz0] = calc_field( ...
        dipoles, 0, 0, 0);

    BcentreVector = [Bx0, By0, Bz0];
    Bcentre = norm(BcentreVector);

    if Bcentre <= 0
        error("Calculated central field is zero.");
    endif

    eB0 = BcentreVector / Bcentre;

    %% -------------------------------------------------------------------
    %% Coarse cylindrical FOV
    %% -------------------------------------------------------------------

    x = -fovRadius:gridStep:fovRadius;
    y = -fovRadius:gridStep:fovRadius;
    z = -fovHalfLength:gridStep:fovHalfLength;

    [X, Y, Z] = meshgrid(x, y, z);

    mask = ...
        (X.^2 + Y.^2 <= fovRadius^2) & ...
        (abs(Z) <= fovHalfLength);

    [Bx, By, Bz] = calc_field(dipoles, X, Y, Z);

    Bmag = sqrt(Bx.^2 + By.^2 + Bz.^2);

    Bparallel = ...
          Bx * eB0(1) ...
        + By * eB0(2) ...
        + Bz * eB0(3);

    BperpX = Bx - Bparallel * eB0(1);
    BperpY = By - Bparallel * eB0(2);
    BperpZ = Bz - Bparallel * eB0(3);

    Bperp = sqrt( ...
          BperpX.^2 ...
        + BperpY.^2 ...
        + BperpZ.^2);

    statsMagnitude = field_homogeneity(Bmag, mask);
    statsParallel  = field_homogeneity(Bparallel, mask);

    maximumPerpendicular = max(Bperp(mask));

    maximumPerpendicularPpm = ...
        maximumPerpendicular ...
        / abs(statsMagnitude.mean) ...
        * 1e6;

    %% -------------------------------------------------------------------
    %% Extrema locations
    %% -------------------------------------------------------------------

    validIndices = find(mask);

    [minimumMagnitude, localIndex] = ...
        min(Bmag(validIndices));

    minimumLinearIndex = ...
        validIndices(localIndex);

    [iy, ix, iz] = ...
        ind2sub(size(Bmag), minimumLinearIndex);

    minimumPosition = ...
        [X(iy,ix,iz), Y(iy,ix,iz), Z(iy,ix,iz)];

    [maximumMagnitude, localIndex] = ...
        max(Bmag(validIndices));

    maximumLinearIndex = ...
        validIndices(localIndex);

    [iy, ix, iz] = ...
        ind2sub(size(Bmag), maximumLinearIndex);

    maximumPosition = ...
        [X(iy,ix,iz), Y(iy,ix,iz), Z(iy,ix,iz)];

    [~, localIndex] = ...
        max(Bperp(validIndices));

    maximumPerpendicularLinearIndex = ...
        validIndices(localIndex);

    [iy, ix, iz] = ...
        ind2sub(size(Bperp), ...
                maximumPerpendicularLinearIndex);

    maximumPerpendicularPosition = ...
        [X(iy,ix,iz), Y(iy,ix,iz), Z(iy,ix,iz)];

    %% -------------------------------------------------------------------
    %% Objective function
    %% -------------------------------------------------------------------

    % Main term: complete FOV peak-to-peak homogeneity.
    objective = ...
          statsMagnitude.peakToPeakPpm ...
        + 0.25 * statsMagnitude.standardDeviationPpm ...
        + 0.10 * maximumPerpendicularPpm;

    % Strong penalty only when mean field falls below the accepted limit.
    if statsMagnitude.mean < minimumMeanField

        fieldDeficit = ...
            (minimumMeanField - statsMagnitude.mean) ...
            / minimumMeanField;

        objective = objective ...
            + 1e7 * fieldDeficit^2;

    endif

    %% -------------------------------------------------------------------
    %% Return results
    %% -------------------------------------------------------------------

    result.gaps = gaps;
    result.Z0 = Z0;

    result.Bcentre = Bcentre;
    result.eB0 = eB0;

    result.statsMagnitude = statsMagnitude;
    result.statsParallel = statsParallel;

    result.maximumPerpendicular = ...
        maximumPerpendicular;

    result.maximumPerpendicularPpm = ...
        maximumPerpendicularPpm;

    result.minimumMagnitude = minimumMagnitude;
    result.minimumPosition = minimumPosition;

    result.maximumMagnitude = maximumMagnitude;
    result.maximumPosition = maximumPosition;

    result.maximumPerpendicularPosition = ...
        maximumPerpendicularPosition;

    result.objective = objective;

endfunction
