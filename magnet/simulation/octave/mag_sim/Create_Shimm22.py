import FreeCAD as App
import Part
import math
import ast
import re
from pathlib import Path

# --- CONFIGURATION ---
ring_path = Path("/home/stanic/Dokumenti/MRI-PROJECTS/shimmer/ring_split/rings/")

ring_outer_r = 110.0
ring_inner_r = 90.0
ring_height = 8.0

hole_w = 8.2
hole_h = 8.2

dot_radius = 0.75
dot_depth = 0.5
dot_gap = 0.6       # Material between pocket edge and dot edge

ring_files = sorted(ring_path.glob("ring_*.txt"))
if not ring_files:
    raise ValueError("No ring_*.txt files found in " + str(ring_path))

doc = App.newDocument("Shim_Rings")

for ring_number, ring_file in enumerate(ring_files, 1):
    # 1. Create the basic ring
    outer_cyl = Part.makeCylinder(ring_outer_r, ring_height)
    inner_cyl = Part.makeCylinder(ring_inner_r, ring_height)
    base_ring_shape = outer_cyl.cut(inner_cyl)

    # 2. Create a centered pocket cutter
    base_hole = Part.makeBox(hole_w, hole_h, ring_height + 2)
    base_hole.translate(App.Vector(-hole_w / 2, -hole_h / 2, -1))

    all_cutters = []
    ring_y = None
    magnet_count = 0

    # 3. Read magnet positions and rotations
    with open(ring_file, encoding="utf-8-sig") as file:
        for line in file:
            if not line.strip():
                continue

            match = re.fullmatch(
                r"(\[.*?\])\s+(\(.*?\))\s+(\S+)", line.strip()
            )
            if match is None:
                raise ValueError("Invalid magnet record: " + line)

            x_sim, y_sim, z_sim = ast.literal_eval(match.group(2))
            angle_deg = float(match.group(3))

            # This file must contain only one ring.
            if ring_y is None:
                ring_y = y_sim
            elif abs(y_sim - ring_y) > 1e-9:
                raise ValueError("Select a file containing only one Y position.")

            # Convert meters to mm and lay the ring flat.
            x = x_sim * 1000
            y = z_sim * 1000

            copied_hole = base_hole.copy()
            copied_hole.rotate(
                App.Vector(0, 0, 0),
                App.Vector(0, 0, 1),
                -angle_deg
            )
            copied_hole.translate(App.Vector(x, y, 0))
            all_cutters.append(copied_hole)

            # North direction in the flat ring plane:
            # angle 0 -> +Y, angle +90 -> +X.
            angle_rad = math.radians(angle_deg)
            dot_offset = hole_h / 2 + dot_gap + dot_radius

            dot_x = x + dot_offset * math.sin(angle_rad)
            dot_y = y + dot_offset * math.cos(angle_rad)

            dot = Part.makeCylinder(
                dot_radius,
                dot_depth + 0.1,
                App.Vector(dot_x, dot_y, ring_height - dot_depth)
            )
            all_cutters.append(dot)
            magnet_count += 1

    if not all_cutters:
        raise ValueError("No magnets found in the selected file.")

    # 4. Combine cutters
    combined_cutters = Part.makeCompound(all_cutters)

    # 5. Cut pockets and marker dots
    final_ring_shape = base_ring_shape.cut(combined_cutters)

    # 6. Display in FreeCAD
    final_obj = doc.addObject("Part::Feature", "Shim_Ring_%02d" % ring_number)
    final_obj.Label = "Shim ring Y=%+.1f mm" % (ring_y * 1000)
    final_obj.Shape = final_ring_shape

    # Keep the flat-ring coordinate conversion as one rigid assembly rotation:
    # Shimmer (X, Y, Z) -> FreeCAD (X, Z, -Y).
    # Place each ring's midplane at its transformed axial coordinate.
    final_obj.Placement.Base = App.Vector(0, 0, -ring_y * 1000 - ring_height / 2)
    print("Created %s with %d magnet pockets." % (final_obj.Label, magnet_count))

doc.recompute()

print("Created %d rings in one document." % len(ring_files))
