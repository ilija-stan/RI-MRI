%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% Project RI-MRI
% Halbach Ring Magnetic Field Simulator
%
% Version 0.2
% 24.08.2026
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear;
close all;
clc;

global MU0;
MU0 = 4*pi*1e-7;                    % Vacuum permeability [H/m]

%% =======================================================================
%% Ring geometry
%% ========================================================================

Ri = 125e-3; % 130e-3;                        % Inner magnet radius [m]
Ro = 137e-3;                        % Outer magnet radius [m]
N  = 48;                            % Number of magnets

Rc = 131e-3;      % Magnet-centre radius [m]

%% =======================================================================
%% Magnet geometry
%%
%% d = radial dimension
%% a = tangential dimension
%% L = axial dimension, along Z
%% ========================================================================

d  = 12e-3;                         % Radial thickness [m]
a  = 12e-3;                         % Tangential width [m]
L  = 30e-3;                         % Axial length [m]

Br = 1.44;                          % Remanence [T], nominal N52

%%%%%%%%%%%%
%%%  26.8.2026
%%%  checking single ring field contribution

magnets = struct([]);

Ztest = [-128.5 -98.5 -65.5 -22.5 ...
          22.5   65.5  98.5 128.5] * 1e-3;

BxSum = 0;

for k = 1:length(Ztest)

    magnets = create_multiring( ...
        Rc, N, d, a, L, Br, Ztest(k));

    dipoles = create_dipoles( ...
        magnets, 5, 5, 11);

    [Bx, By, Bz] = calc_field(dipoles, 0, 0, 0);

    fprintf("Ring %d  z=%7.1f mm   Bx=%9.4f mT\n", ...
        k, Ztest(k)*1e3, Bx*1e3);

    BxSum = BxSum + Bx;

endfor

fprintf("\nSUM = %.6f mT\n", BxSum*1e3);
% return;

%%%% END 26.8.2026



%% =======================================================================
%% Generate Halbach ring
%% ========================================================================
% starting Z0 = [-105, -75, -45, -15, 15, 45, 75, 105] * 1e-3;

Z0 = [-135.50, -97.50, -62.50, -25.50, 25.50, 62.50, 97.50, 135.50] * 1e-3;

% V0 magnets = create_ring(Ri, Ro, N, d, a, L, Br);
magnets = struct([]);

for i = 1:length(Z0)
    ring = create_ring(Rc, N, d, a, L, Br, Z0(i));
    for k = 1:length(ring)
      ring(k).ring = i;
    endfor
    magnets = [magnets, ring];
endfor

% v0
% plot_ring(magnets, Ri, Ro);

%% =======================================================================
%% Replace every cuboid by a grid of elementary dipoles
%%
%% Initial values:
%%   radial:     3 subdivisions
%%   tangential: 3 subdivisions
%%   axial:      7 subdivisions
%%
%% Later try 5 x 5 x 11 and compare the result.
%% ========================================================================

nRadial     =5; % 5;  % 7;  % 5;  %3;
nTangential = 5;  % 5;  % 7;  % 5;  %3;
nAxial      = 11;  % 11;  % 15; % 11; %7;

dipoles = create_dipoles(magnets, nRadial, nTangential, nAxial);

% printf("Magnets: %d\n", length(magnets));
% printf("Dipoles per magnet: %d\n", nRadial*nTangential*nAxial);
% printf("Total elementary dipoles: %d\n\n", rows(dipoles.position));

%% =======================================================================
%% XY calculation plane
%% ========================================================================

mapRadius = 40e-3;                  % Field-map radius [m]
gridStep  = 2e-3;                   % Initial grid step [m]
zPlane    = 0;                      % Central XY plane [m]

x = -mapRadius:gridStep:mapRadius;
y = -mapRadius:gridStep:mapRadius;

[X, Y] = meshgrid(x, y);
Z = zPlane * ones(size(X));

[Bx, By, Bz] = calc_field(dipoles, X, Y, Z);
[Bx0, By0, Bz0] = calc_field(dipoles, 0, 0, 0);
fprintf("BBBcentre = [%9.6f  %9.6f  %9.6f] mT\n", ...
        Bx0*1e3, By0*1e3, Bz0*1e3);

Bmag = sqrt(Bx.^2 + By.^2 + Bz.^2);

%% =======================================================================
%% Central field
%% ========================================================================

[~, ix0] = min(abs(x));
[~, iy0] = min(abs(y));

Bcenter = [Bx(iy0,ix0), By(iy0,ix0), Bz(iy0,ix0)];
B0center = norm(Bcenter);

if B0center <= 0
    error("The calculated central magnetic field is zero.");
endif

eB0 = Bcenter / B0center;           % Unit vector along central B0

% Field component parallel to the central B0 direction
 Bparallel = ...
      Bx * eB0(1) ...
    + By * eB0(2) ...
    + Bz * eB0(3);

% Field perpendicular to central B0 direction
 BperpX = Bx - Bparallel * eB0(1);
 BperpY = By - Bparallel * eB0(2);
 BperpZ = Bz - Bparallel * eB0(3);

 Bperp = sqrt(BperpX.^2 + BperpY.^2 + BperpZ.^2);

 printf("Central field:\n");
 printf("  Bx = %10.4f mT\n", Bcenter(1)*1e3);
 printf("  By = %10.4f mT\n", Bcenter(2)*1e3);
 printf("  Bz = %10.4f mT\n", Bcenter(3)*1e3);
 printf(" |B| = %10.4f mT\n", B0center*1e3);

 printf("Central B0 direction:\n");
 printf("  eB0 = [%+.6f, %+.6f, %+.6f]\n\n", ...
       eB0(1), eB0(2), eB0(3));

%% =======================================================================
%% Homogeneity region
%% ========================================================================

 fovRadius = 25e-3;                  % Circular FOV radius [m]

 roiMask = (X.^2 + Y.^2) <= fovRadius^2;

 statsBmag = field_homogeneity(Bmag, roiMask);
 statsBpar = field_homogeneity(Bparallel, roiMask);

 printf("Circular FOV radius: %.1f mm\n\n", fovRadius*1e3);

 printf("Homogeneity based on |B|:\n");
 print_homogeneity(statsBmag);

 printf("\nHomogeneity based on B parallel to central B0:\n");
 print_homogeneity(statsBpar);

%% 3.8.2026
%% =======================================================================
%% Plot calculated field
%% ========================================================================

plot_field_xy(X, Y, Bmag, Bparallel, Bperp, ...
              roiMask, B0center, fovRadius);
%
%% =======================================================================
%% Directional and plane homogeneity diagnostics
%% ========================================================================

diagnosticHalfRange = 40e-3;      % Analyse +/-40 mm
diagnosticStep      = 2e-3;       % 1 mm sample spacing

fovRadius           = 25e-3;      % Diameter 50 mm
fovHalfLength       = 25e-3;      % Total length 50 mm

diagnostics = analyse_field_geometry( ...
    dipoles, ...
    eB0, ...
    diagnosticHalfRange, ...
    diagnosticStep, ...
    fovRadius, ...
    fovHalfLength);

print_field_diagnostics(diagnostics);

plot_field_diagnostics(diagnostics);

%% =======================================================================
%% Coarse axial ring-position search
%% ========================================================================
% return;
searchResult = search_ring_gaps_2d( ...
    Rc, N, d, a, L, Br);

best = searchResult.best;

printf("\n");
printf("BEST COARSE GEOMETRY\n");
printf("Gaps [mm]: ");
printf("%.2f ", best.gaps*1e3);
printf("\n");

printf("Ring centres [mm]: ");
printf("%.2f ", best.Z0*1e3);
printf("\n");

printf("Mean FOV field: %.4f mT\n", ...
       best.statsMagnitude.mean*1e3);

printf("Homogeneity: %.1f ppm p-p\n", ...
       best.statsMagnitude.peakToPeakPpm);

fineResult = evaluate_ring_geometry( ...
    Rc, N, d, a, L, Br, ...
    best.gaps, ...
    5, 5, 11, ...          % finer magnet discretization
    25e-3, ...
    25e-3, ...
    2e-3, ...              % 2 mm FOV grid
    70e-3);

printf("\nFine validation:\n");
printf("Mean field:       %.6f mT\n", ...
       fineResult.statsMagnitude.mean*1e3);

printf("Peak-to-peak:     %.1f ppm\n", ...
       fineResult.statsMagnitude.peakToPeakPpm);

printf("Standard dev.:    %.1f ppm\n", ...
       fineResult.statsMagnitude.standardDeviationPpm);

printf("Maximum Bperp:    %.1f ppm\n", ...
       fineResult.maximumPerpendicularPpm);
