import FreeCAD as App
import Part
import math

# --- KONFIGURACIJA ---
ring_outer_r = 155.0  # Vanjski radijus prstena
ring_inner_r = 115.0  # Unutarnji radijus prstena
ring_height = 30.0   # Visina (debljina) prstena

rotor_radius = 131  # Udaljenost od središta prstena do središta pravokutne rupe
hole_w = 12.2        # Širina pravokutne rupe
hole_h = 12.2        # Visina pravokutne rupe
num_holes = 48       # Ukupan broj rupa oko kružnice

doc = App.activeDocument()
if not doc:
    doc = App.newDocument("Halbach_Ring_Formula")

# 1. Kreiranje osnovnog prstena (Baza)
outer_cyl = Part.makeCylinder(ring_outer_r, ring_height)
inner_cyl = Part.makeCylinder(ring_inner_r, ring_height)
base_ring_shape = outer_cyl.cut(inner_cyl)

# 2. Kreiranje osnovnog pravokutnika na ishodištu
base_hole = Part.makeBox(hole_w, hole_h, ring_height + 2)
base_hole.translate(App.Vector(-hole_w/2, -hole_h/2, -1))

# Lista za spremanje rezača
all_cutters = []

# 3. Petlja s Vašom formulom: angle_mag = 2 * angle_centar_of_magnet
for i in range(num_holes):
    # Kut pozicije centra magneta na kružnici (phi)
    phi = (2 * math.pi * i) / num_holes
    phi_deg = math.degrees(phi)
    
    # TOČNA FORMULA: Kut rotacije magneta je dvostruko veći od kuta pozicije
    alpha_deg = 2 * phi_deg
    
    # Izračun X i Y koordinata za postavljanje na prsten
    x = rotor_radius * math.cos(phi)
    y = rotor_radius * math.sin(phi)
    
    copied_hole = base_hole.copy()
    
    # 1. Rotacija pravokutnika oko vlastitog središta za izračunati Halbach kut
    copied_hole.rotate(App.Vector(0,0,0), App.Vector(0,0,1), alpha_deg)
    
    # 2. Pomicanje rotiranog pravokutnika na njegovu koordinatu na prstenu
    copied_hole.translate(App.Vector(x, y, 0))
    
    all_cutters.append(copied_hole)

# 4. Spajanje svih rezača u jedan objekt
combined_cutters = all_cutters[0]
for cutter in all_cutters[1:]:
    combined_cutters = combined_cutters.fuse(cutter)

# 5. Konačni rez
final_ring_shape = base_ring_shape.cut(combined_cutters)

# 6. Prikaz u FreeCAD-u
final_obj = doc.addObject("Part::Feature", "Halbach_Dvopolni_Prsten")
final_obj.Shape = final_ring_shape

doc.recompute()

