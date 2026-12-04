import FreeCAD as App
import Part
import math

# --- CONFIGURATION ---
rotor_radius = 136.0  # Distance from center of rotor to center of magnet
magnet_w = 12.0      # Width of block
magnet_h = 12.0      # Height of block
magnet_d = 30.0      # Length of block
num_magnets = 48     # Total blocks around the circle
pole_pairs = 2       # Number of pole pairs (p) for the array math

doc = App.activeDocument()
if not doc:
    doc = App.newDocument("Circular_Halbach_Array")

# 1. Create base box at the global origin
base_shape = Part.makeBox(magnet_w, magnet_h, magnet_d)
# Center the base shape on its own X/Y center for clean rotation
base_shape.translate(App.Vector(-magnet_w/2, -magnet_h/2, 0))

for i in range(num_magnets):
    # 2. Angle position around the circle (phi)
    phi = (2 * math.pi * i) / num_magnets
    phi_deg = math.degrees(phi)
    
    # Halbach orientation formula: alpha = (1 + p) * phi
    alpha_deg = (1 + pole_pairs) * phi_deg
    
    # 3. Calculate positioning coordinates on the circle
    x = rotor_radius * math.cos(phi)
    y = rotor_radius * math.sin(phi)
    
    copied_shape = base_shape.copy()
    
    # Rotate the magnet on its own center axis first to match magnetic vector
    copied_shape.rotate(App.Vector(0,0,0), App.Vector(0,0,1), alpha_deg)
    
    # Move the rotated magnet out to its coordinate on the circle perimeter
    copied_shape.translate(App.Vector(x, y, 0))
    
    # Add to document
    obj = doc.addObject("Part::Feature", f"RotorMagnet_{i+1}")
    obj.Shape = copied_shape

doc.recompute()

