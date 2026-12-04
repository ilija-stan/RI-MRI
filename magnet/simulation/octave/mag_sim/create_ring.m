function magnets = create_ring(Rc, N, d, a, L, Br, z0)

    if Rc <= 0
        error("Rc must be positive.");
    endif

    if N < 4 || fix(N) != N
        error("N must be an integer greater than or equal to 4.");
    endif

    if any([d, a, L, Br] <= 0)
        error("Magnet dimensions and Br must be positive.");
    endif

    if nargin < 7
        z0 = 0;
    endif

    magnets = struct([]);

    for k = 1:N

        theta = (k-1) * 2*pi/N;
        alpha = 2*theta;

        radial = [cos(theta), sin(theta), 0];

        % The physical magnet body rotates with its magnetization axis.
        body_u = [ cos(alpha),  sin(alpha), 0];
        body_v = [-sin(alpha),  cos(alpha), 0];
        axial  = [0, 0, 1];

        magnets(k).id = k;

        magnets(k).theta = theta;
        magnets(k).alpha = alpha;

        magnets(k).r = Rc * radial + [0, 0, z0];

        magnets(k).body_u = body_u;
        magnets(k).body_v = body_v;
        magnets(k).axial  = axial;

        magnets(k).m = body_u;

        magnets(k).Br = Br;
        magnets(k).d  = d;
        magnets(k).a  = a;
        magnets(k).L  = L;

    endfor

endfunction
