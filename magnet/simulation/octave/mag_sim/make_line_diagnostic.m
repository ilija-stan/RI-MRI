function line = make_line_diagnostic( ...
        coordinate, ...
        Bx, By, Bz, ...
        eB0, ...
        roiHalfWidth)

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

    roiMask = abs(coordinate) <= roiHalfWidth;

    line.coordinate = coordinate;

    line.Bx = Bx;
    line.By = By;
    line.Bz = Bz;

    line.Bmag = Bmag;
    line.Bparallel = Bparallel;
    line.Bperp = Bperp;

    line.roiHalfWidth = roiHalfWidth;
    line.roiMask = roiMask;

    line.statsMagnitude = ...
        field_homogeneity(Bmag, roiMask);

    line.statsParallel = ...
        field_homogeneity(Bparallel, roiMask);

    line.maxPerpendicular = max(Bperp(roiMask));

    line.maxPerpendicularPpm = ...
        line.maxPerpendicular ...
        / line.statsMagnitude.mean ...
        * 1e6;

endfunction
