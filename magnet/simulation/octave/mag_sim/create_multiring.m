function magnets = create_multiring( ...
        Rc, N, d, a, L, Br, Z0)

    magnets = struct([]);

    nextId = 1;

    for ringIndex = 1:length(Z0)

        ring = create_ring( ...
            Rc, N, d, a, L, Br, Z0(ringIndex));

        % Give every magnet a unique global ID.
        for k = 1:length(ring)
            ring(k).ringId = ringIndex;
            ring(k).localId = ring(k).id;
            ring(k).id = nextId;

            nextId = nextId + 1;
        endfor

        magnets = [magnets, ring];

    endfor

endfunction
