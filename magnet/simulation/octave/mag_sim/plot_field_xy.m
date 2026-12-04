function plot_field_xy(X, Y, Bmag, Bparallel, Bperp, ...
                       roiMask, B0center, fovRadius)

    xMm = X * 1e3;
    yMm = Y * 1e3;

    roiAngle = linspace(0, 2*pi, 360);

    %% -------------------------------------------------------------------
    %% Absolute field magnitude
    %% -------------------------------------------------------------------

    figure;

    imagesc(xMm(1,:), yMm(:,1), Bmag*1e3);

    axis xy;
    axis equal;
    axis tight;

    xlabel("X [mm]");
    ylabel("Y [mm]");
    title("Magnetic field magnitude |B| [mT]");

    colorbar;
    hold on;

    plot(fovRadius*1e3*cos(roiAngle), ...
         fovRadius*1e3*sin(roiAngle), ...
         "k--", "LineWidth", 1.5);

    %% -------------------------------------------------------------------
    %% Field error relative to centre
    %% -------------------------------------------------------------------

    fieldErrorPpm = ...
        (Bmag - B0center) / B0center * 1e6;

    % Hide values outside the requested circular map only if desired.
    % Here the complete rectangular calculation area remains visible.

    figure;

    imagesc(xMm(1,:), yMm(:,1), fieldErrorPpm);

    axis xy;
    axis equal;
    axis tight;

    xlabel("X [mm]");
    ylabel("Y [mm]");
    title("|B| deviation from centre [ppm]");

    colorbar;
    hold on;

    plot(fovRadius*1e3*cos(roiAngle), ...
         fovRadius*1e3*sin(roiAngle), ...
         "k--", "LineWidth", 1.5);

    %% -------------------------------------------------------------------
    %% Perpendicular field
    %% -------------------------------------------------------------------

    perpendicularRatioPpm = Bperp / B0center * 1e6;

    figure;

    imagesc(xMm(1,:), yMm(:,1), perpendicularRatioPpm);

    axis xy;
    axis equal;
    axis tight;

    xlabel("X [mm]");
    ylabel("Y [mm]");
    title("Field perpendicular to central B0 [ppm]");

    colorbar;
    hold on;

    plot(fovRadius*1e3*cos(roiAngle), ...
         fovRadius*1e3*sin(roiAngle), ...
         "k--", "LineWidth", 1.5);

endfunction
