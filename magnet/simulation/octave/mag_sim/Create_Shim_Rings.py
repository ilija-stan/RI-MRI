# Run inside FreeCAD. Select the Shimmer mag_position.txt file when prompted.
# Global coordinates match Shimmer: bore along Y, ring plane XZ.
import ast
import math
import re
from collections import defaultdict

import FreeCAD as App
import FreeCADGui as Gui
import Part
try:
    from PySide import QtWidgets
except ImportError:
    from PySide import QtGui as QtWidgets

# All CAD dimensions are millimeters. Input coordinates are meters.
OUTER_DIAMETER = 220.0
INNER_DIAMETER = 180.0
CENTER_RADIUS = 100.0
RING_THICKNESS = 8.0
MAGNET_SIZE = 8.0
POCKET_CLEARANCE = 0.2  # Total additional pocket width, not per side
DOT_DIAMETER = 1.5
DOT_DEPTH = 0.5
DOT_EDGE_GAP = 0.6  # Material between pocket edge and dot edge
SHOW_MAGNETS = False
# Empty list builds all occupied rings. Example: [-9.0] builds Y=-9 mm only.
SELECT_Y_MM = []


def read_rings(path):
    rings = defaultdict(list)
    addresses = set()
    positions = set()
    pattern = re.compile(r'(\[.*?\])\s+(\(.*?\))\s+(\S+)')
    with open(path, encoding='utf-8-sig') as source:
        for number, line in enumerate(source, 1):
            if not line.strip():
                continue
            try:
                match = pattern.fullmatch(line.strip())
                if match is None:
                    raise ValueError('Expected [address] (x, y, z) angle')
                address = tuple(ast.literal_eval(match[1]))
                position = tuple(float(v) * 1000 for v in ast.literal_eval(match[2]))
                angle = float(match[3])
                if len(address) != 3 or len(position) != 3:
                    raise ValueError('Address and position require three entries')
                if not all(math.isfinite(v) for v in (*position, angle)):
                    raise ValueError('Non-finite coordinate or angle')
                x, y, z = position
                if abs(math.hypot(x, z) - CENTER_RADIUS) > 0.001:
                    raise ValueError('Center radius differs from 100 mm')
                key = tuple(round(v, 6) for v in position)
                if address in addresses or key in positions:
                    raise ValueError('Duplicate address or center position')
                addresses.add(address)
                positions.add(key)
                rings[round(y, 6)].append((address, x, z, angle))
            except (ValueError, TypeError, SyntaxError) as error:
                raise ValueError(f'Line {number}: {error}') from error
    if not rings:
        raise ValueError('No magnets found')
    return rings


def build_ring(doc, ring_number, y, magnets):
    width = MAGNET_SIZE + POCKET_CLEARANCE
    half_thickness = RING_THICKNESS / 2
    axis = App.Vector(0, 1, 0)
    origin = App.Vector(0, 0, 0)
    base = App.Vector(0, y - half_thickness, 0)
    shape = Part.makeCylinder(OUTER_DIAMETER / 2, RING_THICKNESS, base, axis)
    shape = shape.cut(Part.makeCylinder(INNER_DIAMETER / 2, RING_THICKNESS, base, axis))
    group = doc.addObject('App::DocumentObjectGroup', f'RingGroup{ring_number:02d}')
    group.Label = f'Ring {ring_number:02d} | Y={y:+.3f} mm | {len(magnets)} magnets'

    for address, x, z, angle in magnets:
        center = App.Vector(x, y, z)
        rotation = App.Rotation(axis, angle)
        north = rotation.multVec(App.Vector(0, 0, 1))
        pocket = Part.makeBox(width, RING_THICKNESS + 2, width,
                              App.Vector(-width / 2, -half_thickness - 1, -width / 2))
        pocket.rotate(origin, axis, angle)
        pocket.translate(center)
        if shape.common(pocket).Volume < 0.99 * width * width * RING_THICKNESS:
            raise ValueError(f'Pocket {address} intersects a boundary or another pocket')
        shape = shape.cut(pocket)

        # Dot on +Y face, beyond the pocket's local +Z (north) edge.
        offset = width / 2 + DOT_EDGE_GAP + DOT_DIAMETER / 2
        dot_base = App.Vector(x + offset * north.x, y + half_thickness - DOT_DEPTH,
                              z + offset * north.z)
        dot = Part.makeCylinder(DOT_DIAMETER / 2, DOT_DEPTH + 0.1, dot_base, axis)
        expected = math.pi * (DOT_DIAMETER / 2) ** 2 * DOT_DEPTH
        if shape.common(dot).Volume < 0.99 * expected:
            raise ValueError(f'North dot {address} has insufficient material')
        shape = shape.cut(dot)

        if SHOW_MAGNETS:
            cube = Part.makeBox(MAGNET_SIZE, MAGNET_SIZE, MAGNET_SIZE,
                                App.Vector(-MAGNET_SIZE / 2, -MAGNET_SIZE / 2, -MAGNET_SIZE / 2))
            cube.rotate(origin, axis, angle)
            cube.translate(center)
            item = doc.addObject('Part::Feature', 'Magnet_' + '_'.join(map(str, address)))
            item.Label = f'{address} | angle={angle:.3f} deg'
            item.Shape = cube
            item.ViewObject.ShapeColor = (0.85, 0.2, 0.2)
            item.ViewObject.Transparency = 40
            group.addObject(item)

    shape = shape.removeSplitter()
    if shape.isNull() or not shape.isValid() or len(shape.Solids) != 1:
        raise ValueError(f'Ring at Y={y} did not produce one valid solid')
    ring = doc.addObject('Part::Feature', f'ShimRing{ring_number:02d}')
    ring.Label = f'Shim ring {ring_number:02d} Y={y:+.3f} mm'
    ring.Shape = shape
    ring.addProperty('App::PropertyDistance', 'AxialY', 'Shimmer')
    ring.AxialY = y
    ring.addProperty('App::PropertyInteger', 'MagnetCount', 'Shimmer')
    ring.MagnetCount = len(magnets)
    ring.ViewObject.ShapeColor = (0.8, 0.8, 0.85)
    group.addObject(ring)
    App.Console.PrintMessage(f'Created {ring.Label}: {len(magnets)} pockets and north dots\n')


def main():
    if not (0 < INNER_DIAMETER < OUTER_DIAMETER and RING_THICKNESS > 0):
        raise ValueError('Invalid ring dimensions')
    if POCKET_CLEARANCE < 0 or DOT_DIAMETER <= 0 or not (0 < DOT_DEPTH < RING_THICKNESS):
        raise ValueError('Invalid pocket or dot dimensions')
    path, _ = QtWidgets.QFileDialog.getOpenFileName(None, 'Select Shimmer magnet positions', '',
                                                  'Text files (*.txt);;All files (*)')
    if not path:
        return
    rings = read_rings(path)
    selected = [(i, y, records) for i, (y, records) in enumerate(sorted(rings.items()), 1)
                if not SELECT_Y_MM or any(abs(y - wanted) < 0.001 for wanted in SELECT_Y_MM)]
    if not selected:
        raise ValueError('No rings match SELECT_Y_MM')
    doc = App.newDocument('RI_Proton_Shim_Rings')
    doc.openTransaction('Build shim rings')
    try:
        for i, y, records in selected:
            build_ring(doc, i, y, records)
        doc.recompute()
        doc.commitTransaction()
    except Exception:
        doc.abortTransaction()
        raise
    Gui.activeDocument().activeView().viewAxonometric()
    Gui.activeDocument().activeView().fitAll()
    App.Console.PrintMessage('Done. Dot marks the NORTH face. Dots are on the +Y face.\n'
                            'Select only a Shim ring object when exporting its printable STL.\n')


try:
    main()
except Exception as error:
    App.Console.PrintError(f'Shim-ring macro: {error}\n')
    QtWidgets.QMessageBox.critical(None, 'Shim-ring macro', str(error))
