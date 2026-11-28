"""Flat case for the Bruce ESP32-C5 carrier PCB (100 x 130 mm) -> STL.

Run:  python build_case.py        (needs: pip install manifold3d trimesh numpy)

Parts (exports/):
  base.stl  tray that holds the PCB; SMA/IR holes on the TOP wall, 5 switch
            slots on the LEFT wall, USB-C + BOOT/EN pinholes on the BOTTOM wall.
            Print floor-down.
  lid.stl   top plate: 2.8" TFT window, CardKB window, 5-way nav hole.
            Print outer face down (z=0 in this file).
  plate.stl both parts laid out for one print bed.

Case coordinates: X to the right, Y up toward the antenna (top) edge, as the
PCB is drawn in mechanical/board_outline.scad. Units mm.
"""
import os
import numpy as np
import trimesh
from manifold3d import Manifold

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "exports")
os.makedirs(OUT, exist_ok=True)

# ---------------- PCB / case ----------------
PCB_W, PCB_H, PCB_T = 100.0, 130.0, 1.6
PCB_HOLE_INSET = 3.5
WALL, CLEAR = 2.4, 0.5
OFF = WALL + CLEAR                         # PCB origin inside the case
OW, OH = PCB_W + 2 * OFF, PCB_H + 2 * OFF  # outer footprint

FLOOR = 2.0
SEAT_H = 4.0                               # PCB sits on posts this high
PCB_TOP = FLOOR + SEAT_H + PCB_T           # z of the PCB top face
MODULE_CLEAR = 18.0                        # tallest plugged module + lid-mounted screen
WALL_H = PCB_TOP + MODULE_CLEAR            # base wall height
PLATE_T = 2.4
TOTAL_H = WALL_H + PLATE_T
RIM_H, RIM_T, RIM_CLR = 3.0, 1.2, 0.25     # lid lip that locates in the base walls

SCREW_D, POST_OD = 2.6, 6.0                # M3 self-tap pilot / post diameter


def pcb(x, y):
    return OFF + x, OFF + y


# ---------------- top wall (antennas / IR) ----------------
SMA_D = 6.8                                # SMA bulkhead thread 6.35 + clearance
SMA_Z = PCB_TOP + 10.0
SMA_PCB_X = (14.0, 86.0)                   # CC1101 (left), NRF24 (right)
IR_D, IR_Z = 5.0, PCB_TOP + 4.0
IR_PCB_X = (40.0, 60.0)                    # IR TX, IR RX

# ---------------- left wall switches (SS-12F15 x5) ----------------
SW_PCB_Y = [43.0 + 14.0 * i for i in range(5)]   # CC1101, NRF24, NFC, GPS, IR (bottom->top)
SW_LEN, SW_H, SW_Z = 12.0, 6.0, PCB_TOP + 2.5

# ---------------- bottom wall ----------------
USB_W, USB_H = 11.0, 5.0                   # USB-C slot
USB_PCB_X = 50.0
PIN_D = 3.0
PIN_PCB_X = (30.0, 70.0)                   # BOOT, EN

# ---------------- TFT 2.8" ILI9341 V1.2 (86 x 50, active 57.6 x 43.2) ----------------
TFT_L, TFT_W = 86.0, 50.0
TFT_WIN_L, TFT_WIN_W = 59.0, 45.0
TFT_WIN_DX = 13.5                          # window offset from module edge (along L)
TFT_HOLES = [(3.75, 4.0), (3.75, 46.0), (82.25, 4.0), (82.25, 46.0)]
TFT_X0 = (OW - TFT_L) / 2
TFT_Y0 = 74.0
SO_OD, SO_ID, SO_H = 5.0, 2.4, 3.5

# ---------------- CardKB (84 x 54) ----------------
KB_POCKET_L, KB_POCKET_W = 85.0, 55.0
KB_WIN_L, KB_WIN_W = 76.0, 46.0            # opening for the key deck
KB_X0 = (OW - KB_POCKET_L) / 2
KB_Y0 = 8.0
KB_PEGS = [(4.0, 4.0), (80.0, 4.0), (4.0, 50.0), (80.0, 50.0)]   # M2.2 board holes
PEG_D = 2.0

# ---------------- 5-way nav (stick head only) ----------------
NAV_D = 9.0
NAV_X, NAV_Y = OW / 2, 68.5


# ---------------- helpers ----------------
def box(x0, x1, y0, y1, z0, z1):
    return Manifold.cube([x1 - x0, y1 - y0, z1 - z0]).translate([x0, y0, z0])


def cyl_z(cx, cy, z0, z1, d, seg=48):
    return Manifold.cylinder(z1 - z0, d / 2, d / 2, seg).translate([cx, cy, z0])


def cyl_y(cx, cz, y0, y1, d, seg=48):
    return (Manifold.cylinder(y1 - y0, d / 2, d / 2, seg)
            .rotate([-90, 0, 0]).translate([cx, y0, cz]))


def post_positions():
    h = PCB_HOLE_INSET
    return [pcb(x, y) for x in (h, PCB_W - h) for y in (h, PCB_H - h)]


# ---------------- parts ----------------
def base():
    m = box(0, OW, 0, OH, 0, WALL_H) - box(WALL, OW - WALL, WALL, OH - WALL, FLOOR, WALL_H + 1)
    for cx, cy in post_positions():
        m += cyl_z(cx, cy, FLOOR - 0.1, FLOOR + SEAT_H, POST_OD)
        # screw pilot, with a countersink so the head sits flush under the floor
        m -= cyl_z(cx, cy, -1, FLOOR + SEAT_H + 1, SCREW_D)
        m -= Manifold.cylinder(2.0, 3.0, 1.3, 32).translate([cx, cy, -0.01])
    # top wall: SMA + IR holes
    for px in SMA_PCB_X:
        m -= cyl_y(pcb(px, 0)[0], SMA_Z, OH - WALL - 1, OH + 1, SMA_D)
    for px in IR_PCB_X:
        m -= cyl_y(pcb(px, 0)[0], IR_Z, OH - WALL - 1, OH + 1, IR_D)
    # left wall: switch slots
    for py in SW_PCB_Y:
        cy = pcb(0, py)[1]
        m -= box(-1, WALL + 1, cy - SW_LEN / 2, cy + SW_LEN / 2, SW_Z - SW_H / 2, SW_Z + SW_H / 2)
    # bottom wall: USB-C + BOOT/EN pinholes
    ux = pcb(USB_PCB_X, 0)[0]
    uz = PCB_TOP + 1.5
    m -= box(ux - USB_W / 2, ux + USB_W / 2, -1, WALL + 1, uz - USB_H / 2, uz + USB_H / 2)
    for px in PIN_PCB_X:
        m -= cyl_y(pcb(px, 0)[0], PCB_TOP + 1.0, -1, WALL + 1, PIN_D)
    return m


def lid():
    """Outer face at z=0, cavity side up."""
    m = box(0, OW, 0, OH, 0, PLATE_T)
    o = WALL + RIM_CLR
    m += (box(o, OW - o, o, OH - o, PLATE_T, PLATE_T + RIM_H)
          - box(o + RIM_T, OW - o - RIM_T, o + RIM_T, OH - o - RIM_T, PLATE_T - 1, PLATE_T + RIM_H + 1))
    # screw tubes down to the PCB top face
    for cx, cy in post_positions():
        m += cyl_z(cx, cy, PLATE_T, PLATE_T + MODULE_CLEAR, POST_OD)
        m -= cyl_z(cx, cy, 0.8, PLATE_T + MODULE_CLEAR + 1, SCREW_D)

    # TFT window + standoffs
    wx = TFT_X0 + TFT_WIN_DX
    wy = TFT_Y0 + (TFT_W - TFT_WIN_W) / 2
    m -= box(wx, wx + TFT_WIN_L, wy, wy + TFT_WIN_W, -1, PLATE_T + 1)
    for hx, hy in TFT_HOLES:
        cx, cy = TFT_X0 + hx, TFT_Y0 + hy
        m += cyl_z(cx, cy, PLATE_T - 0.2, PLATE_T + SO_H, SO_OD)
        m -= cyl_z(cx, cy, PLATE_T, PLATE_T + SO_H + 1, SO_ID)

    # CardKB: key window, locating ribs round the board, pegs through its mount holes
    kx = KB_X0 + (KB_POCKET_L - KB_WIN_L) / 2
    ky = KB_Y0 + (KB_POCKET_W - KB_WIN_W) / 2
    m -= box(kx, kx + KB_WIN_L, ky, ky + KB_WIN_W, -1, PLATE_T + 1)
    for (x0, x1, y0, y1) in (
        (KB_X0 - 1.2, KB_X0, KB_Y0 + 12, KB_Y0 + 24),
        (KB_X0 - 1.2, KB_X0, KB_Y0 + 31, KB_Y0 + 43),
        (KB_X0 + KB_POCKET_L, KB_X0 + KB_POCKET_L + 1.2, KB_Y0 + 12, KB_Y0 + 24),
        (KB_X0 + KB_POCKET_L, KB_X0 + KB_POCKET_L + 1.2, KB_Y0 + 31, KB_Y0 + 43),
        (KB_X0 + 12, KB_X0 + 28, KB_Y0 - 1.2, KB_Y0),
        (KB_X0 + 57, KB_X0 + 73, KB_Y0 - 1.2, KB_Y0),
        (KB_X0 + 12, KB_X0 + 28, KB_Y0 + KB_POCKET_W, KB_Y0 + KB_POCKET_W + 1.2),
        (KB_X0 + 57, KB_X0 + 73, KB_Y0 + KB_POCKET_W, KB_Y0 + KB_POCKET_W + 1.2),
    ):
        m += box(x0, x1, y0, y1, PLATE_T, PLATE_T + 3.0)
    for px, py in KB_PEGS:
        m += cyl_z(KB_X0 + 0.5 + px, KB_Y0 + 0.5 + py, PLATE_T, PLATE_T + 2.6, PEG_D)

    # nav hole
    m -= cyl_z(NAV_X, NAV_Y, -1, PLATE_T + 1, NAV_D)
    return m


def save(m, name):
    mm = m.to_mesh()
    tm = trimesh.Trimesh(np.array(mm.vert_properties)[:, :3], np.array(mm.tri_verts))
    tm.export(os.path.join(OUT, name))
    print(f"{name}: watertight={tm.is_watertight} size={np.round(tm.extents, 1)}")


def check_layout():
    """Fail if the lid features collide with each other or the screw tubes."""
    tubes = [cyl_z(cx, cy, 0, 40, POST_OD) for cx, cy in post_positions()]
    kb = box(KB_X0, KB_X0 + KB_POCKET_L, KB_Y0, KB_Y0 + KB_POCKET_W, 0, 40)
    tft = box(TFT_X0, TFT_X0 + TFT_L, TFT_Y0, TFT_Y0 + TFT_W, 0, 40)
    nav = cyl_z(NAV_X, NAV_Y, 0, 40, NAV_D + 2)
    for name, a in (("keyboard", kb), ("tft", tft), ("nav", nav)):
        for i, t in enumerate(tubes):
            assert (a ^ t).volume() < 1e-6, f"{name} overlaps screw tube {i}"
    for (n1, a), (n2, b) in ((("keyboard", kb), ("tft", tft)),
                             (("keyboard", kb), ("nav", nav)),
                             (("tft", tft), ("nav", nav))):
        assert (a ^ b).volume() < 1e-6, f"{n1} overlaps {n2}"
    assert TFT_Y0 + TFT_W < OH - WALL, "tft outside case"
    print("layout check OK")


if __name__ == "__main__":
    check_layout()
    b, l = base(), lid()
    save(b, "base.stl")
    save(l, "lid.stl")
    save(Manifold.batch_boolean([b, l.translate([0, OH + 15, 0])], 0), "plate.stl")
    print(f"outer {OW:.1f} x {OH:.1f} x {TOTAL_H:.1f} mm; screw ~M3x{int(round(TOTAL_H + 3.5))}")
