function [Bx, By, Bz] = calc_field(dipoles, X, Y, Z)

    global MU0;

    if !isequal(size(X), size(Y), size(Z))
        error("X, Y and Z must have identical dimensions.");
    endif

    Bx = zeros(size(X));
    By = zeros(size(X));
    Bz = zeros(size(X));

    coefficient = MU0 / (4*pi);

    numberDipoles = rows(dipoles.position);

    for k = 1:numberDipoles

        rx = X - dipoles.position(k,1);
        ry = Y - dipoles.position(k,2);
        rz = Z - dipoles.position(k,3);

        r2 = rx.^2 + ry.^2 + rz.^2;

        % Prevent division by zero if a calculation point accidentally
        % lies exactly on an elementary dipole.
        if any(r2(:) == 0)
            error("A field point coincides with an elementary dipole.");
        endif

        r = sqrt(r2);
        r5 = r2.^2 .* r;
        r3 = r2 .* r;

        mx = dipoles.moment(k,1);
        my = dipoles.moment(k,2);
        mz = dipoles.moment(k,3);

        mDotR = mx*rx + my*ry + mz*rz;

        Bx = Bx + coefficient * ...
            (3*rx.*mDotR./r5 - mx./r3);

        By = By + coefficient * ...
            (3*ry.*mDotR./r5 - my./r3);

        Bz = Bz + coefficient * ...
            (3*rz.*mDotR./r5 - mz./r3);

    endfor

endfunction
