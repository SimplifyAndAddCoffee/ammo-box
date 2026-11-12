# Parametric Zero-Hardware Ammo Box (120+ Calibers & Can Optimizer)

The ultimate customizable ammunition storage box system—100% hardware-free, featuring captive print-in-place sliding dovetail latches, anti-lift interlocks, positive sliding lids, and an automated **Ammo Can Fitment Engine** with desiccant canister and loading tray accessories.

---

### Key Features

* **Zero Hardware Required**: Dual sliding dovetail latches print in place inside the lid sidewalls—no screws, metal pins, or springs.
* **Positive Anti-Lift Lockup**: Front (+X) and rear (-X) interlock pins physically prevent lid splay or peeling open when dropped.
* **120+ Built-In Calibers**: Handgun, PDW, rifle, magnum, safari big-bore, and ANSI/SAAMI shotshells.
* **Hex vs. Square Packing**: Choose dense hex nesting (+12–15% capacity with interlocking ends) or standard Cartesian grids.
* **Ammo Can Fitment Engine**: Evaluates Upright, Side, and End stacking across US Mil-Spec and commercial ammo cans (Harbor Freight, MTM, Plano) and finds leftover space for custom desiccant containers.
* **Desiccant & Tray Accessories**: Automatically sizes vented desiccant containers and drop-in skeletonized loading trays for upright cans.

---

### How to Use the Customizer

1. **Select Primary Box Config** (`[1. Primary Box Configuration]`):
   - Choose your caliber in `selected_cartridge_name`.
   - Set `box_rows` and `box_columns` (> 0).
   - Instant low-poly preview will display the approximate box shape, exploded lid mockup, and 3D readout of dimensions, round count, and print-in-place latch clearances.
2. **Optional Ammo Can Packing Leaderboard** (`[2. Ammo Can Fitment & Packing Engine]`):
   - Select your target ammo can in `container_preset`.
   - The preview text instantly ranks the top 2 arrangements for Upright, Side Stack, and End Stack orientations, calculates winning desiccant container placement (`Side`, `Top`, or `None`), and checks loading tray compatibility.
3. **Export Your STLs**:
   - In `render_part`, select the part you want to export (`box_no_backing`, `lid_pip`, `dessicant_can`, `loading_tray`, etc.).
   - Click **Generate / Create Thing** (or press **F6** -> **F7** in desktop OpenSCAD).
   *(Note: The full-geometry preview inside Thingiverse may time out, but selecting the export part and generating exports cleanly!)*

---

### What Parts to Print

1. **Box Body**: Set `render_part = "box_no_backing"`.
2. **Sliding Lid**: Set `render_part = "lid_pip"` (recommended, includes captive sliding latches) or `"lid_no_backing"` (latchless detent slide).
3. **Optional Desiccant Canister**: Set `render_part = "dessicant_can"` (plated canister body and sliding dovetail lid sized for your can's leftover space).
4. **Optional Loading Tray**: Set `render_part = "loading_tray"` (skeletonized base plate and handles for upright ammo cans).
5. **Optional Stacking Lip**: Set `render_part = "stacking_lip"` (glue-in perimeter ring for interlocked box stacking).
6. **Optional Lapping Tool**: Set `render_part = "lapping_cartridge"` (wrap with 400-grit sandpaper on a drill shank for glass-smooth pocket bore finishing).

---

### Printing & Slicing Tips

* **Layer Height**: `0.20 mm` recommended (essential for accurate latch dovetail clearances and snap detents).
* **Perimeters & Infill**: 3–4 wall perimeters, 15–20% infill (Gyroid recommended).
* **Support Settings for Print-in-Place Lids (`lid_pip`)**:
  * **DO NOT use automatic supports or tree supports!** They will penetrate the internal slider tracks and permanently weld the latches shut.
  * Use manual **Support Enforcers ONLY on the bottom overhang lip** of the sliding latch piece, set to **"On Build Plate Only"**.
* **Outer Brim**: Recommended (4–5 mm) to prevent corner warping on long boxes. If printing boxes with stacking channels, use **"Outer brim only"** so brim is not generated inside the bottom recess.
* **Freeing the Latches**: Once the lid has completely cooled, push each thumb slider firmly forward. You will hear a crisp snap as the bridge tack breaks, freeing the latch to slide smoothly.

---

### Advanced Tools & Source Code on GitHub

For automated CLI batch export scripts (Python & PowerShell), preset configuration databases (`ammo_box.json`), multi-can optimizer solvers, and modular source files, visit the project repository on GitHub:

🔗 **[GitHub Repository: Parametric Ammunition Storage Box](https://github.com/SimplifyAndAddCoffee/ammo-box)**

---

### License

Shared under **Creative Commons - Attribution - ShareAlike (CC BY-SA 4.0)**. Print, remix, and share!
