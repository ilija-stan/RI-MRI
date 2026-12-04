import FreeCAD as App
import Part
import math

# --- KONFIGURACIJA ---
ring_outer_r = 155.0  # Vanjski radijus prstena
ring_inner_r = 125.0  # Unutarnji radijus prstena
ring_height = 30.0   # Visina (debljina) prstena

rotor_radius = 136  # Udaljenost od središta prstena do središta pravokutne rupe
hole_w = 12.1        # Širina pravokutne rupe
hole_h = 12.1        # Visina pravokutne rupe
num_holes = 48       # Ukupan broj rupa oko kružnice
pole_pairs = 2       # Broj parova polova (p) za Halbachov izračun kuta

doc = App.activeDocument()
if not doc:
    doc = App.newDocument("Halbach_Ring_Cutter")

# 1. Kreiranje osnovnog prstena (Baza)
outer_cyl = Part.makeCylinder(ring_outer_r, ring_height)
inner_cyl = Part.makeCylinder(ring_inner_r, ring_height)
base_ring_shape = outer_cyl.cut(inner_cyl)

# 2. Kreiranje osnovnog pravokutnika za rezanje na ishodištu
# Radimo ga malo višim od prstena (ring_height + 2) kako bi rez bio savršeno čist bez skrivenih stjenki
base_hole = Part.makeBox(hole_w, hole_h, ring_height + 2)
# Centriramo pravokutnik na vlastitu X/Y os i spuštamo ga za -1 po Z osi radi čistog reza
base_hole.translate(App.Vector(-hole_w/2, -hole_h/2, -1))

# Lista u koju ćemo spremati sve generirane pravokutnike za rezanje
all_cutters = []

# 3. Petlja za postavljanje i rotiranje svakog rezača po Halbach formuli
for i in range(num_holes):
    # Kutna pozicija na kružnici (phi)
    phi = (2 * math.pi * i) / num_holes
    phi_deg = math.degrees(phi)
    
    # Halbach formula za orijentaciju magneta: alpha = (1 + p) * phi
    alpha_deg = (1 + pole_pairs) * phi_deg
    
    # Izračun X i Y koordinata na prstenu
    x = rotor_radius * math.cos(phi)
    y = rotor_radius * math.sin(phi)
    
    copied_hole = base_hole.copy()
    
    # Prvo rotiramo pravokutnik oko vlastite osi za Halbach kut
    copied_hole.rotate(App.Vector(0,0,0), App.Vector(0,0,1), alpha_deg)
    
    # Zatim ga pomičemo na njegovu poziciju na prstenu
    copied_hole.translate(App.Vector(x, y, 0))
    
    all_cutters.append(copied_hole)

# 4. Spajanje svih pravokutnika u jedan zajednički objekt za rezanje (Fuse)
combined_cutters = all_cutters[0]
for cutter in all_cutters[1:]:
    combined_cutters = combined_cutters.fuse(cutter)

# 5. Oduzimanje (Cut) - Izrezivanje rupa iz prstena
final_ring_shape = base_ring_shape.cut(combined_cutters)

# 6. Prikazivanje rezultata u FreeCAD stablo (Tree View)
final_obj = doc.addObject("Part::Feature", "Halbach_Rotor_Prsten")
final_obj.Shape = final_ring_shape

# Osvježavanje dokumenta
doc.recompute()

