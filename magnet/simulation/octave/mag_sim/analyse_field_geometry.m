function diagnostics = analyse_field_geometry( ...
        dipoles, ...
        eB0, ...
        halfRange, ...
        step, ...
        fovRadius, ...
        fovHalfLength)

    if halfRange <= 0 || step <= 0
        error("halfRange and step must be positive.");
    endif

    if fovRadius <= 0 || fovHalfLength <= 0
        error("FOV dimensions must be positive.");
    endif

    %% ===================================================================
    %% Centre lines
    %% ===================================================================

    coordinate = -halfRange:step:halfRange;

    numberPoints = length(coordinate);

    zerosLine = zeros(1, numberPoints);

    %% X line: B(x,0,0)

    [BxX, ByX, BzX] = calc_field( ...
        dipoles, ...
        coordinate, ...
        zerosLine, ...
        zerosLine);

    lineX = make_line_diagnostic( ...
        coordinate, BxX, ByX, BzX, eB0, fovRadius);

    %% Y line: B(0,y,0)

    [BxY, ByY, BzY] = calc_field( ...
        dipoles, ...
        zerosLine, ...
        coordinate, ...
        zerosLine);

    lineY = make_line_diagnostic( ...
        coordinate, BxY, ByY, BzY, eB0, fovRadius);

    %% Z line: B(0,0,z)

    [BxZ, ByZ, BzZ] = calc_field( ...
        dipoles, ...
        zerosLine, ...
        zerosLine, ...
        coordinate);

    lineZ = make_line_diagnostic( ...
        coordinate, BxZ, ByZ, BzZ, eB0, fovHalfLength);

    diagnostics.lineX = lineX;
    diagnostics.lineY = lineY;
    diagnostics.lineZ = lineZ;

    %% ===================================================================
    %% Central XY plane, z = 0
    %% ===================================================================

    planeAxis = -halfRange:step:halfRange;

    [Xxy, Yxy] = meshgrid(planeAxis, planeAxis);
    Zxy = zeros(size(Xxy));

    [Bx, By, Bz] = calc_field(dipoles, Xxy, Yxy, Zxy);

    maskXY = (Xxy.^2 + Yxy.^2) <= fovRadius^2;

    diagnostics.planeXY = make_plane_diagnostic( ...
        Xxy, Yxy, Zxy, ...
        Bx, By, Bz, ...
        eB0, maskXY, ...
        "XY", "X", "Y");

    %% ===================================================================
    %% Central XZ plane, y = 0
    %% ===================================================================

    [Xxz, Zxz] = meshgrid(planeAxis, planeAxis);
    Yxz = zeros(size(Xxz));

    [Bx, By, Bz] = calc_field(dipoles, Xxz, Yxz, Zxz);

    maskXZ = ...
        (abs(Xxz) <= fovRadius) & ...
        (abs(Zxz) <= fovHalfLength);

    diagnostics.planeXZ = make_plane_diagnostic( ...
        Xxz, Yxz, Zxz, ...
        Bx, By, Bz, ...
        eB0, maskXZ, ...
        "XZ", "X", "Z");

    %% ===================================================================
    %% Central YZ plane, x = 0
    %% ===================================================================

    [Yyz, Zyz] = meshgrid(planeAxis, planeAxis);
    Xyz = zeros(size(Yyz));

    [Bx, By, Bz] = calc_field(dipoles, Xyz, Yyz, Zyz);

    maskYZ = ...
        (abs(Yyz) <= fovRadius) & ...
        (abs(Zyz) <= fovHalfLength);

    diagnostics.planeYZ = make_plane_diagnostic( ...
        Xyz, Yyz, Zyz, ...
        Bx, By, Bz, ...
        eB0, maskYZ, ...
        "YZ", "Y", "Z");

    %% ===================================================================
    %% Full cylindrical 3D FOV
    %% ===================================================================

    x3 = -fovRadius:step:fovRadius;
    y3 = -fovRadius:step:fovRadius;
    z3 = -fovHalfLength:step:fovHalfLength;

    [X3, Y3, Z3] = meshgrid(x3, y3, z3);

    cylinderMask = ...
        (X3.^2 + Y3.^2 <= fovRadius^2) & ...
        (abs(Z3) <= fovHalfLength);

    [Bx3, By3, Bz3] = calc_field(dipoles, X3, Y3, Z3);

    Bmag3 = sqrt(Bx3.^2 + By3.^2 + Bz3.^2);

    Bparallel3 = ...
          Bx3 * eB0(1) ...
        + By3 * eB0(2) ...
        + Bz3 * eB0(3);

    BperpX3 = Bx3 - Bparallel3 * eB0(1);
    BperpY3 = By3 - Bparallel3 * eB0(2);
    BperpZ3 = Bz3 - Bparallel3 * eB0(3);

    Bperp3 = sqrt( ...
          BperpX3.^2 ...
        + BperpY3.^2 ...
        + BperpZ3.^2);

    diagnostics.volume.radius = fovRadius;
    diagnostics.volume.halfLength = fovHalfLength;

    diagnostics.volume.statsMagnitude = ...
        field_homogeneity(Bmag3, cylinderMask);

    diagnostics.volume.statsParallel = ...
        field_homogeneity(Bparallel3, cylinderMask);

    diagnostics.volume.maxPerpendicular = ...
        max(Bperp3(cylinderMask));

    diagnostics.volume.meanMagnitude = ...
        mean(Bmag3(cylinderMask));

    diagnostics.volume.maxPerpendicularPpm = ...
        diagnostics.volume.maxPerpendicular ...
        / diagnostics.volume.meanMagnitude ...
        * 1e6;

        %% =======================================================================
%% Locations of extrema inside cylindrical FOV
%% ========================================================================

validIndices = find(cylinderMask);

%% Minimum |B|

[minimumMagnitude, localIndex] = min(Bmag3(validIndices));
minimumIndex = validIndices(localIndex);

[iy, ix, iz] = ind2sub(size(Bmag3), minimumIndex);

diagnostics.volume.minimumMagnitude = minimumMagnitude;
diagnostics.volume.minimumPosition = ...
    [X3(iy,ix,iz), Y3(iy,ix,iz), Z3(iy,ix,iz)];

%% Maximum |B|

[maximumMagnitude, localIndex] = max(Bmag3(validIndices));
maximumIndex = validIndices(localIndex);

[iy, ix, iz] = ind2sub(size(Bmag3), maximumIndex);

diagnostics.volume.maximumMagnitude = maximumMagnitude;
diagnostics.volume.maximumPosition = ...
    [X3(iy,ix,iz), Y3(iy,ix,iz), Z3(iy,ix,iz)];

%% Maximum perpendicular field

[maximumPerpendicular, localIndex] = max(Bperp3(validIndices));
maximumPerpendicularIndex = validIndices(localIndex);

[iy, ix, iz] = ...
    ind2sub(size(Bperp3), maximumPerpendicularIndex);

diagnostics.volume.maximumPerpendicular = maximumPerpendicular;
diagnostics.volume.maximumPerpendicularPosition = ...
    [X3(iy,ix,iz), Y3(iy,ix,iz), Z3(iy,ix,iz)];

endfunction
