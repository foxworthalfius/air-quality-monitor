# Air-quality monitor enclosure

Two-part 3D-printed enclosure for a household air-quality / temp / humidity monitor.

- **MCU:** M5StickS3 (ESP32-S3), 48 × 24 × 15 mm
- **Sensors:** M5 ENV Pro (32 × 24 × 8 mm, BME688) + M5 CO2L (48 × 24 × 16 mm, SCD41)
- **Bus:** M5 1-to-3 HUB unit (32 × 24 × 10.8 mm)
- **Power:** Anker USB-C adapter into the StickS3

## Verified unit geometry

All dimensions and connector faces below come from M5Stack's own dimensional drawings
(`UNIT-HUB_Model_Size`, `K150-sticks3`, `U104`/`U169` drawings), not reseller listings.

| Unit | L × W × T (mm) | Grove socket location |
|---|---|---|
| StickS3 | 48 × 24 × 15 | one HY2.0-4P on the **same short end as the USB-C**, side by side; 16-pin Hat2 bus on the opposite short end; magnet + 2× M2 on the back |
| ENV Pro | 32 × 24 × 8 | one on a **short end**, 10 mm wide in a 16 mm step, 7 mm in from the edge; faces along the 32 mm axis |
| CO2L | 48 × 24 × 16 | one on a **short end**, 16 mm wide, 12 mm in from the edge; faces along the 48 mm axis |
| 1-to-3 Hub | 32 × 24 × **10.8** | **3 sockets side-by-side on one short end, 1 on the opposite short end** — all face along the 32 mm axis |

Two consequences worth knowing before printing:

- Every unit has its socket on a **short end**, aimed along the **long axis**. Since the pods
  are long in Y, each cable must turn 90° to cross the divider in X. That is fine for silicone
  Grove cables, but the slots must sit where the bend happens.
- The hub is **1-in/3-out on opposite ends**, not four ports on one face. In the current bay
  its long axis runs along Y, so all three output cables double back to reach the divider.
  A v4 with the hub rotated (long axis along X, outputs facing the divider) is the clean fix —
  it needs the divider moved +2 mm to give the bay 32.8 mm.

StickS3 I2C: **SDA = GPIO 9 (yellow), SCL = GPIO 10 (white)** on `M5.Ex_I2C`. GPIO 47/48 are
the *internal* bus (BMI270, ES8311, LCD) — do not confuse them with the Grove port.

Addresses: CO2L (SCD41) `0x62`, ENV Pro (BME688) `0x77`. The BME688 address depends on SDO;
M5's text says 0x77 while the schematic ties SDO to GND (→ 0x76), so probe both.

## Repository layout

```
enclosure.scad            OpenSCAD source — the 4 printable modules (v8)
stl/                      print-ready STLs, exported from enclosure.scad
  01-hub-pod-base.stl     sensor + hub pod, base       86.4 × 66 × 22 mm
  02-hub-pod-lid.stl      sensor + hub pod, lid        84.0 × 66 × 4.8 mm
  03-mcu-pod-base.stl     StickS3 pod, base            31.4 × 53.6 × 22 mm
  04-mcu-pod-lid.stl      StickS3 pod, lid             31.4 × 53.6 × 3.2 mm
firmware/                 Arduino/PlatformIO sketch + build config (see its README)
viewer/                   self-contained 3D viewer (three.js vendored, no CDN)
  index.html              interactive model, ?file=&view= presets
  wiring.html             wiring diagram built on M5Stack product photos
  photos/                 official product shots used by the diagram
  vendor/                 three.js r160, vendored so it works offline
scripts/export-stl.sh     regenerate stl/ from enclosure.scad
renders/                  current preview renders
versions/                 superseded SCAD revisions (v3–v8) and their renders
```

Regenerate the STLs after editing the SCAD:

```bash
OPENSCAD=/path/to/openscad ./scripts/export-stl.sh
```

**Bump `ASSET_V` in `viewer/index.html` whenever you re-export**, or the browser will
serve the previous geometry from cache and the model will disagree with the printed part.

The two pods dock via a T-rail / T-slot; the MCU pod slides onto the hub pod and lifts off.

## v8 — lid placement + lid mirroring (current)

Two defects, both from the pod growing 64 → 84 mm and the lid being installed flipped.

**1. Lid overhang (what you saw).** The viewer placed the hub lid with a hardcoded
`pos:[64,0,z]`, a literal left over from the v3 64 mm pod. At 84 mm that put the lid 20 mm too
far left — overhanging the docked MCU pod and leaving 20 mm of the pod's right edge uncovered.
Fixed by measuring the lid's width from its own mesh, so it cannot drift again.

**2. Lid features mirrored.** The lid is printed rim-up and flipped to install, because the rim
is a 1.75 mm locating lip that has to enter the cavity. That flip mirrors X — so the vent
columns were landing over the **hub bay** instead of ENV, and the MCU lid's T-slot notch was on
the wrong side (it must sit over the slot at x 28.6..31.4).

Fixed in `enclosure.scad` by writing the lid features **pre-mirrored** (`installed = PW − x − w`):
sensor lid vents at x 3..30 (ENV) and 39..78 (CO2L); MCU lid notch at x 0 and window at 7.9.
Read the parts in the SCAD as print orientation — after the install flip they land correctly.

**3. Stale geometry in the browser.** The viewer fetched the STLs by fixed URL, so a re-export
was invisible until a hard refresh. Added `ASSET_V` to the loader — **bump it when you
re-export**, or the model will disagree with the printed part.

Verified: both lids watertight, 0 OpenSCAD warnings; in the top view the CO2L (7 slots, amber)
and ENV (5 slots, green) vent columns now sit over their own units.

## v7 — MCU pod venting

Correcting an earlier claim: the MCU pod was **never sealed**. It already had a 648 mm² screen
window in the lid plus 73.5 mm² of connector cutouts, 33 mm² at BtnB and an 80.6 mm² T-slot
notch — **835 mm², about 50% of the pod footprint**. That is why the StickS3 never cooked.

What v7 adds is *directed* venting, which is the part that actually matters for the sensors:

- **4 slots (2.5 × 3 mm) in the MCU lid** just beyond the screen window, over the ESP32-S3 and
  antenna end. Placed 1.5 mm clear of the window and 0.9 mm clear of the rim, so no paper-thin
  bridges.
- **2 slots (3 × 8 mm) in the MCU pod's OUTER wall** near the SoC. That wall faces away from
  the sensor pod, so the MCU's heat exits outwards instead of soaking through the docked wall
  into the sensor bay.

Pod is now ~54% open. Both parts re-exported: 0 OpenSCAD warnings, watertight, and the removed
material matches the design exactly (base 96.0 mm³ for two 2 mm through-slots, lid 60.0 mm³ for
four 2 mm plate slots).

## v6 — CO2L flipped to the left

CO2L rotated 180° and moved left so its base sits against the same wall as the hub. The pod
shrinks again: **84 × 66** (v5 was 96 × 66).

```
x  2..34  y 40..64   hub   32×24   input −X (wall cutout), 3 outputs +X
x  2..50  y  8..32   CO2L  48×24   rotated 180° → socket on the +X face (x=50)
x 50..82  y 40..64   ENV   32×24   socket on the −X face (x=50)
```

The narrow corridor is gone — the three socket faces now open into one connected 1,824 mm²
zone (x 34..50 alongside the hub, plus x 50..82 under ENV), which is better for wiring than a
16 mm slot. Four tie-off posts sit in the open right-hand floor, clear of every plug path.

**CO2L orientation matters:** 180° puts the socket on the opposite face, so the unit goes in
with its socket end toward the **right** (x=50). Inserted the other way, the cable faces the
side wall.

Footprint history: v3 64×88 = 5,632 · v4 76×104 = 7,904 · v5 96×66 = 6,336 · **v6 84×66 = 5,544**.

## v5 — wide layout

All three units rotated to lie along X, the hub and ENV Pro sharing a bottom edge, and one
12 mm channel between the hub's outputs and both sensor sockets.

```
pod 96 × 66 × 22    (v4 was 76 × 104 — 1,568 mm² less footprint, 47% fill vs 37%)
  x  2..34   hub   32×24   y 40..64   input −X (wall cutout), 3 outputs +X
  x 34..46   channel 12 mm, full length
  x 46..78   ENV   32×24   y 40..64   bottom in line with the hub
  x 46..94   CO2L  48×24   y  8..32   row below
```

The pod is now wider than it is deep, so the assembly sits along X. Leftover floor under the
hub carries four tie-off posts for coiling the spare cable and the CO2L slack.

**Rotation note:** rotating CW turns a socket sitting on the −Y face toward −X. ENV Pro needs
no flip; **CO2L must go in with its socket end toward the bottom wall** so that after the
rotation it faces the channel. Insert it the other way and the cable points at the end wall.

STLs: `01-hub-pod-base.stl`, `02-hub-pod-lid.stl` re-exported — 0 warnings, watertight.
v4 kept as `enclosure_v4.scad`, v3 as `enclosure_v3.scad`.

## v4 — rotated hub + cable channel

Answering "rotate the units so the ports face each other": **the hub rotation is right, the
sensor rotations are not possible in this width.**

- **Hub rotated 90° CW** ✓ — its single input now faces the stick (−X) and all three outputs
  face the sensors (+X). This is the rotation that actually shortens the stick→hub run.
- **ENV Pro rotated 90° CW** — direction is correct (socket would face the hub), but the unit
  is 32 mm long and the bay is 28 mm wide: **4 mm too big**.
- **CO2L rotated 90° CCW** — two problems: it is 48 mm long (**20 mm too big for the bay**), and
  CCW turns its socket *away* from the hub. (Rotating it CW — or flipping the unit 180° first —
  is what faces the hub.)
- Rotating all three would need a pod about **96 mm wide** just for the units plus the channel.
  Keeping the sensors in-line costs nothing: their sockets already face each other.

### v4 geometry

```
pod 76 × 104 × 22   (v3 was 64 × 88)
  x  2..34   hub, rotated: input −X through a left-wall cutout, 3 outputs +X
  x 34..46   12 mm cable channel, full length
  x 46..74   sensors   CO2L y 4..52 (socket +Y) · ENV y 70..102 (socket −Y)
```

The two sensor sockets face each other across an 18 mm manifold, so both plugs sit in one
place and the channel collects all three runs. The channel has a 4 mm guide rail, three tuck
posts, and two pass-throughs into the sensor bay.

**What this costs:** +12 mm width, +16 mm length, and the hub column keeps voids above and
below the hub — the hub's input has to line up with the MCU pod's connector cutout at
y 50–54, so it cannot slide to fill that space. The corridor and manifold are working space
for plugs and cable bends, not dead air.

STLs re-exported from `enclosure.scad` (0 OpenSCAD warnings, watertight). v3 is kept as
`enclosure_v3.scad` if you want to go back.

## Fit check — real units in v3

The viewer now models each unit from its M5Stack drawing (body, Grove sockets, screen,
vent grids) rather than as a plain block. Toggle **Electronics** to see them; turn **Wiring**
off for solid bodies (wiring mode dims them so cables read through).

| Unit | Size L×W×T | Bay (inner) | Length used | Clear at socket end | Plug needs |
|---|---|---|---|---|---|
| StickS3 | 48 × 24 × 15 | 49.2 × 25.2 | 48 | 0.6 mm — **but** connectors exit through wall cutouts | 10 mm (solved by cutouts) |
| ENV Pro | 32 × 24 × 8 | 33.2 × 28 | 32 | 0.2 mm | 10 mm |
| CO2L | 48 × 24 × 16 | 49.2 × 28 | 48 | 0.0 mm | 10 mm |
| 1-to-3 Hub | 32 × 24 × 10.8 | 84 × 30.4 | 32 | 10 mm at the 3 outputs, **0 mm** at the input (locator ribs) | 10 mm |

**The units fit geometrically but cannot be plugged in.** Every M5 Unit puts its Grove socket
on a short end, so the plug + cable needs ~10 mm of clear space beyond that face. The sensor
bay spends 81.6 mm of its 84 mm on the two units plus the divider — 2.4 mm of slack for two
plugs that need ~20 mm. The hub's input is pinned against its locator ribs.

The StickS3 is the one that works, because its connectors deliberately pass through cutouts
in the pod wall.

**Fix for v4 (length only):** grow the pod 88 → **106 mm**
(2 wall + 10 plug + 48 CO2L + 2 div + 32 ENV + 10 plug + 2 wall). Width, height, the divider,
the MCU pod and the T-rail all stay as they are. Cables can run *above* the units — the tallest
is 16 mm against 20 mm of interior height — so no extra width is needed either.

## 3D viewer (local web page)

Interactive model, served from this machine:

- LAN: **http://192.168.0.33:8089**
- Tailscale: **http://100.84.188.91:8089**

Orbit with drag, zoom with scroll, right-drag to pan. Toggles: **Exploded**, **Ghost shells**,
**Electronics**, **Lids**, plus preset views (Iso / Front / Top / Side / MCU pod) and auto-rotate.

`viewer/` holds a self-contained copy of three.js (no CDN, works offline), the four STLs, and
`assembly.html` — the static 4-panel reference sheet.

Backed by `~/.config/systemd/user/aqm-viewer.service` (enabled, restarts on failure):

```bash
systemctl --user status aqm-viewer      # state
systemctl --user restart aqm-viewer     # after editing viewer/index.html
journalctl --user -u aqm-viewer -n 30   # why it died
```

It is an unauthenticated static file server on the LAN — fine for a CAD viewer, but do not
port-forward it.

## Wiring

Three Grove (HY2.0-4P) cables, no soldering:

| From | To | Note |
|---|---|---|
| StickS3 Grove port | any port on the 1-to-3 HUB | 20 cm cable |
| HUB port 2 | ENV Pro (BME688, `0x77`) | through the divider slot at y 54–68 mm |
| HUB port 3 | CO2L (SCD41, `0x62`) | through the divider slot at y 12–26 mm |
| HUB port 4 | — | spare |

**The HUB is a passive splitter** — M5's docs state the three expanded ports are *directly
connected*, so all four are electrically identical. There is no "input" port; any one can
feed the sensors. This works only because the two sensors sit on different I2C addresses.

Pinout (identical on all three cables): **Black = GND · Red = 5 V · Yellow = SDA (G9) ·
White = SCL (G10)**.

### The one line of code the wiring depends on

The StickS3's Grove 5 V rail is **disabled by default** in M5Unified — the interface starts in
input mode. Without this call the sensors get no power and nothing appears on the bus:

```cpp
M5.Power.setExtOutput(true);   // EXT_5V output on
```

USB-C remains the power input; this only enables the Grove rail. Do not feed 5 V into the
Grove port while in output mode.

Power budget: ENV Pro ≈ 5 mA, CO2L ≈ 20 mA average, HUB ≈ 0. The Stick's Grove output is
rated 4.88 V @ 0.38 A, so roughly 15× margin.

Diagram: `viewer/wiring.html` (also at `http://192.168.0.33:8089/wiring.html`) — built on
M5Stack's official product photos with each cable terminating on the real socket; the static
render is `renders/wiring-photos.png`. In the 3D
viewer, the **Wiring** toggle draws the three cable runs through the enclosure's slots.

## Print settings

- 0.2 mm layers, **no supports**
- Lids print upside-down (rim up)
- 3 perimeters, 20 % infill is plenty — nothing here is load-bearing
- PETG preferred for the sensor pod: the CO2L runs warm and PLA in a closed box drifts

## Fixes applied vs the original design

1. **USB-C and Grove were on opposite ends.** On the real StickS3 both connectors are
   side-by-side on the *same* (bottom) edge, with the 16-pin Hat2 bus on the screen edge.
   Both cutouts now share the bottom end.
2. **MCU lid was 29.2 mm wide against a 31.4 mm pod** — left the T-slot wall exposed.
   Widened to 31.4 mm, with a notch over the slot mouth so the rail still slides in.
3. **Cavity 20 mm deep for a 15 mm device** — the stick would rattle ~5 mm and the screen
   sat recessed behind the lid window. Added a 3 mm floor riser and reduced the lid rim
   depth 2.8 → 1.2 mm so the screen meets the lid.
4. **Hub→ENV cable slot was 12 mm** — a Grove HY2.0 plug is ~12.5 mm. Widened to 14 mm
   (the CO2L slot was already 14).
5. **BtnB window was on the wrong side.** BtnB is on the device's right, but the right wall is
   the T-slot and faces the hub when docked. The stick is now **rotated 180° in the pocket**, so
   BtnB faces the free (left) wall and stays reachable while docked. Connector cutouts moved to
   the opposite end to match, and the rail/slot went back to their original centred position.
   The power button (BtnA) is now covered — acceptable, since external power keeps the unit running.

## Assumptions to verify before printing

- **BtnB is assumed to be near the top-right** (screen end), the standard StickC-family
  position. The window spans y 37–46 mm and is 9 mm tall to give margin. If your unit's
  button sits lower, move the window — the slot is short enough now that any part of the
  right wall above y ≈ 37 mm is free.
- **USB-C / Grove X positions** on the bottom edge were estimated from product photos
  (USB-C left of centre, Grove right). Check against your board; the cutouts are 10 / 11 mm
  wide and can be nudged in the SCAD.

## Known limitation

The stick is rotated 180° so BtnB is exposed, which means **the screen reads upside down
relative to the enclosure's natural orientation**. Two ways to handle it, both trivial:

- **Firmware:** `display.setRotation(3)` — one line, keeps the hub and airflow on the
  planned side.
- **Physically:** stand the enclosure the other way round; the pods dock identically.

## Airflow

The sensor bay has slots on the right wall (6 × 3 mm for CO2L, 4 × 4 mm for ENV Pro) and
three cross-vents in the lid. Keep the right wall clear of furniture — 2–3 cm is enough.
Do not seal the lid: the BME688 and SCD41 both need ambient exchange, and a closed box
reads its own heat.
