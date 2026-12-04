function plot_field_diagnostics(diagnostics)

    %% ===================================================================
    %% Centre-line plot: B parallel to central B0
    %% ===================================================================

    figure;
    hold on;
    grid on;

    plot( ...
        diagnostics.lineX.coordinate * 1e3, ...
        diagnostics.lineX.Bparallel * 1e3, ...
        "LineWidth", 1.5);

    plot( ...
        diagnostics.lineY.coordinate * 1e3, ...
        diagnostics.lineY.Bparallel * 1e3, ...
        "LineWidth", 1.5);

    plot( ...
        diagnostics.lineZ.coordinate * 1e3, ...
        diagnostics.lineZ.Bparallel * 1e3, ...
        "LineWidth", 1.5);

    xlabel("Position [mm]");
    ylabel("B parallel [mT]");

    title("Field variation along centre lines");

    legend( ...
        "B(x,0,0)", ...
        "B(0,y,0)", ...
        "B(0,0,z)", ...
        "location", "best");

    %% ===================================================================
    %% Centre-line deviation in ppm
    %% ===================================================================

    centreIndexX = ...
        find(abs(diagnostics.lineX.coordinate) == ...
             min(abs(diagnostics.lineX.coordinate)), 1);

    centreIndexY = ...
        find(abs(diagnostics.lineY.coordinate) == ...
             min(abs(diagnostics.lineY.coordinate)), 1);

    centreIndexZ = ...
        find(abs(diagnostics.lineZ.coordinate) == ...
             min(abs(diagnostics.lineZ.coordinate)), 1);

    B0X = diagnostics.lineX.Bparallel(centreIndexX);
    B0Y = diagnostics.lineY.Bparallel(centreIndexY);
    B0Z = diagnostics.lineZ.Bparallel(centreIndexZ);

    errorX = ...
        (diagnostics.lineX.Bparallel - B0X) ...
        / abs(B0X) * 1e6;

    errorY = ...
        (diagnostics.lineY.Bparallel - B0Y) ...
        / abs(B0Y) * 1e6;

    errorZ = ...
        (diagnostics.lineZ.Bparallel - B0Z) ...
        / abs(B0Z) * 1e6;

    figure;
    hold on;
    grid on;

    plot( ...
        diagnostics.lineX.coordinate * 1e3, ...
        errorX, ...
        "LineWidth", 1.5);

    plot( ...
        diagnostics.lineY.coordinate * 1e3, ...
        errorY, ...
        "LineWidth", 1.5);

    plot( ...
        diagnostics.lineZ.coordinate * 1e3, ...
        errorZ, ...
        "LineWidth", 1.5);

    xlabel("Position [mm]");
    ylabel("Deviation from centre [ppm]");

    title("Centre-line B0 error");

    legend( ...
        "X direction", ...
        "Y direction", ...
        "Z direction", ...
        "location", "best");

    %% ===================================================================
    %% Plane maps
    %% ===================================================================

    plot_diagnostic_plane(diagnostics.planeXY);
    plot_diagnostic_plane(diagnostics.planeXZ);
    plot_diagnostic_plane(diagnostics.planeYZ);

endfunction


function plot_diagnostic_plane(plane)

    switch plane.name
        case "XY"
            horizontal = plane.X;
            vertical = plane.Y;

        case "XZ"
            horizontal = plane.X;
            vertical = plane.Z;

        case "YZ"
            horizontal = plane.Y;
            vertical = plane.Z;

        otherwise
            error("Unknown diagnostic plane: %s", plane.name);
    endswitch

    centreValue = plane.Bparallel( ...
        ceil(rows(plane.Bparallel)/2), ...
        ceil(columns(plane.Bparallel)/2));

    errorPpm = ...
        (plane.Bparallel - centreValue) ...
        / abs(centreValue) ...
        * 1e6;

    figure;

    imagesc( ...
        horizontal(1,:) * 1e3, ...
        vertical(:,1) * 1e3, ...
        errorPpm);

    axis xy;
    axis equal;
    axis tight;

    xlabel(sprintf("%s [mm]", plane.horizontalAxisName));
    ylabel(sprintf("%s [mm]", plane.verticalAxisName));

    title(sprintf("%s plane: Bparallel deviation [ppm]", ...
          plane.name));

    colorbar;

endfunction
