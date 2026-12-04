function dipoles = create_dipoles(magnets, nU, nV, nAxial)

    global MU0;

    subdivisions = [nU, nV, nAxial];

    if any(subdivisions < 1) || any(fix(subdivisions) != subdivisions)
        error("All subdivision counts must be positive integers.");
    endif

    numberMagnets = length(magnets);
    dipolesPerMagnet = nU * nV * nAxial;
    totalDipoles = numberMagnets * dipolesPerMagnet;

    dipoles.position = zeros(totalDipoles, 3);
    dipoles.moment   = zeros(totalDipoles, 3);
    dipoles.magnetId = zeros(totalDipoles, 1);

    index = 0;

    for k = 1:numberMagnets

        magnet = magnets(k);

        % Magnet dimensions along its local body axes:
        %
        % body_u: first 12 mm axis, aligned with magnetization
        % body_v: second 12 mm axis, perpendicular in XY plane
        % axial:  30 mm Z axis

        du = magnet.d / nU;
        dv = magnet.a / nV;
        dz = magnet.L / nAxial;

        voxelVolume = du * dv * dz;

        % Magnetization magnitude [A/m]
        magnetization = magnet.Br / MU0;

        % Magnetic moment of one elementary dipole [A*m^2]
        elementaryMoment = ...
            magnetization * voxelVolume * magnet.m;

        % Positions of voxel centres in the magnet's local coordinates
        uPositions = ((1:nU) - 0.5) * du - magnet.d/2;
        vPositions = ((1:nV) - 0.5) * dv - magnet.a/2;
        axialPositions = ...
            ((1:nAxial) - 0.5) * dz - magnet.L/2;

        for iu = 1:nU
            for iv = 1:nV
                for iz = 1:nAxial

                    index = index + 1;

                    localOffset = ...
                          uPositions(iu)     * magnet.body_u ...
                        + vPositions(iv)     * magnet.body_v ...
                        + axialPositions(iz) * magnet.axial;

                    dipoles.position(index,:) = ...
                        magnet.r + localOffset;

                    dipoles.moment(index,:) = elementaryMoment;
                    dipoles.magnetId(index) = magnet.id;

                endfor
            endfor
        endfor

    endfor

endfunction
