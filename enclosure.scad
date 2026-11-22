// v6 — CO2L rotated 180° and moved left so its base sits against the same wall as the hub.
//      Pod shrinks again: 84 × 66 (v5 was 96 × 66).
//
// Layout (top view, X right, Y up):
//   x  2..34  y 40..64   hub    32×24  input −X (wall cutout), 3 outputs +X
//   x  2..50  y  8..32   CO2L   48×24  rotated 180° → socket on the +X face (x=50)
//   x 50..82  y 40..64   ENV    32×24  socket on the −X face (x=50)
//
// All three socket faces open into one connected middle zone (1,824 mm²) instead of a
// narrow corridor — that is the space the wiring lives in.
//
// CO2L orientation: 180° puts the socket on the opposite face, so the unit goes in with the
// socket end toward the RIGHT (x=50). Inserted the other way the cable would face the wall.
//
// Print: 0.2 mm layers, no supports, lid upside down.

PW = 84;  PL = 66; PH = 22;
W  = 2;   F  = 2;

module sensor_hub_pod_base() {
    difference() {
        union() {
            difference() {
                cube([PW, PL, PH]);
                translate([W, W, F]) cube([PW-2*W, PL-2*W, PH]);
            }
            // ---- T-rail cleat, left wall (unchanged: y 20..48) ----
            translate([-1.2, 23.0, 3.0]) cube([1.2, 22.0, 16.0]);
            translate([-2.4, 20.0, 3.0]) cube([1.2, 28.0, 16.0]);

            // ---- hub locator rail ----
            translate([4.0, 38.0, F]) cube([30.0, 2.0, 4.0]);
            // ---- CO2L locator rails (top and bottom of its row) ----
            translate([4.0,  6.0, F]) cube([44.0, 2.0, 4.0]);
            translate([4.0, 32.0, F]) cube([44.0, 2.0, 3.0]);
            // ---- ENV locator rail ----
            translate([52.0, 38.0, F]) cube([28.0, 2.0, 4.0]);

            // ---- cable tie-off posts in the open middle zone (clear of every plug path) ----
            for (x = [60.0, 72.0])
                for (y = [10.0, 20.0])
                    translate([x, y, F]) cube([2.0, 2.0, 8.0]);
        }

        // ---- hub input plug exits through the left wall, aligned with the MCU pod cutout ----
        translate([-0.5, 49.0, 5.5]) cube([3.0, 12.0, 10.0]);

        // ---- airflow: right wall beside ENV ----
        for (y = [42, 47, 52, 57, 62])
            translate([PW-2.6, y, 5.0]) cube([3.0, 3.0, 13.0]);

        // ---- airflow: top wall above ENV and above the hub ----
        for (x = [54, 60, 66, 72, 78])
            translate([x, PL-2.5, 5.0]) cube([3.0, 4.5, 13.0]);
        for (x = [6, 12, 18, 24, 30])
            translate([x, PL-2.5, 5.0]) cube([3.0, 4.5, 13.0]);

        // ---- airflow: bottom wall below CO2L (its bay, under the unit) ----
        for (x = [6, 12, 18, 24, 30, 36, 42])
            translate([x, -2.0, 5.0]) cube([3.0, 4.5, 13.0]);
    }
}

module sensor_hub_pod_lid() {
    difference() {
        union() {
            cube([PW, PL, 2.0]);
            translate([2.25, 2.25, 2.0])
                difference() {
                    cube([PW-4.5, PL-4.5, 2.8]);
                    translate([1.75, 1.75, -0.1]) cube([PW-8.0, PL-8.0, 3.0]);
                }
        }
        // NOTE: this lid is printed rim-up and FLIPPED to install (the rim is a locating
        // lip that must enter the pod), and that flip mirrors X. So the vent columns are
        // written pre-mirrored: installed position = 84 - x - 3.
        // vents over ENV  (installed x 54..81)
        for (x = [3, 9, 15, 21, 27])
            translate([x, 41.0, -0.5]) cube([3.0, 22.0, 6.0]);
        // vents over CO2L (installed x 6..45) — the sensor grid faces the lid
        for (x = [39, 45, 51, 57, 63, 69, 75])
            translate([x, 9.0, -0.5]) cube([3.0, 22.0, 6.0]);
    }
}

module sticks3_mcu_pod_base() {
    difference() {
        union() {
            cube([31.4, 53.6, 22.0]);
            translate([2.0, 2.0, 2.0]) cube([25.2, 49.2, 3.0]);
        }
        translate([2.0, 2.0, 5.0]) cube([25.2, 49.2, 17.0]);
        translate([28.6, 19.6, 3.0]) cube([1.4, 28.8, 20.0]);
        translate([30.0, 22.6, 3.0]) cube([2.0, 22.8, 20.0]);
        translate([4.5, 50.6, 6.0]) cube([10.0, 3.5, 9.0]);
        translate([15.5, 50.6, 6.0]) cube([11.0, 3.5, 9.0]);
        translate([-0.5, 3.0, 6.0]) cube([3.0, 11.0, 9.0]);
        // FIX: exhaust slots on the OUTER (left) wall near the SoC, so the MCU pod
        //      dumps heat away from the sensor pod instead of through the docked wall.
        translate([-0.5, 43.0, 8.0]) cube([3.0, 3.0, 8.0]);
        translate([-0.5, 47.0, 8.0]) cube([3.0, 3.0, 8.0]);
    }
}

module sticks3_mcu_pod_lid() {
    difference() {
        union() {
            cube([31.4, 53.6, 2.0]);
            translate([2.25, 2.25, 2.0])
                difference() {
                    cube([24.7, 48.7, 1.2]);
                    translate([1.55, 1.55, -0.1]) cube([21.6, 45.6, 2.0]);
                }
        }
        // NOTE: pre-mirrored for the install flip (installed position = 31.4 - x - width).
        translate([0.0, 19.6, -0.5]) cube([2.8, 28.8, 6.0]);   // T-slot notch -> lands 28.6..31.4
        translate([7.9, 8.0, -0.5]) cube([18.0, 36.0, 6.0]);   // screen window -> lands 5.5..23.5
        // vent slots over the ESP32-S3 end -> land at x 7..23, clear of window and rim
        for (x = [8.4, 12.9, 17.4, 21.9])
            translate([x, 45.5, -0.5]) cube([2.5, 3.0, 6.0]);
    }
}

sensor_hub_pod_base();
