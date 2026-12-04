function Z0 = ring_positions_from_gaps(L, gaps)

    if length(gaps) != 4
        error("gaps must contain [g1 g2 g3 g4].");
    endif

    if L <= 0
        error("Ring axial length L must be positive.");
    endif

    if any(gaps < 0)
        error("Ring gaps cannot be negative.");
    endif

    g1 = gaps(1);
    g2 = gaps(2);
    g3 = gaps(3);
    g4 = gaps(4);

    % Central pair: g1 is the face-to-face central gap.
    z1 = L/2 + g1/2;

    % Remaining gaps occur between neighboring ring faces.
    z2 = z1 + L + g2;
    z3 = z2 + L + g3;
    z4 = z3 + L + g4;

    Z0 = [-z4, -z3, -z2, -z1, ...
           z1,  z2,  z3,  z4];

endfunction
