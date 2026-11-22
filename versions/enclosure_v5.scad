// v5 — all three units rotated to lie along X, hub and ENV sharing a bottom edge,
//      single 12 mm cable channel between the hub's outputs and both sensor sockets.
//
// Why v5: the pod becomes WIDE (96 × 66) instead of tall (76 × 104). Rotating the sensors
// only became possible because the pod is now wide enough for their 32/48 mm lengths.
//
// Layout (top view, X right, Y up):
//   x  2..34   hub    32×24   rotated CW — input −X (stick side), 3 outputs +X
//   x 34..46   channel 12 mm, full length — all cable runs and the spare loop
//   x 46..78   ENV    32×24   rotated CW — socket −X, bottom edge y=40 (in line with the hub)
//   x 46..94   CO2L   48×24   rotated CW — socket −X, row below
//
// CO2L note: rotating CW turns the socket that was on its −Y face toward −X, so the unit
// goes in with the socket end toward the bottom wall. ENV needs no flip (its socket is
// already on the −Y face).
//
// Print: 0.2 mm layers, no supports, lids upside down.

PW = 96;  PL = 66; PH = 22;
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

            // ---- hub locator rail (bottom edge only; the top wall locates the other side) ----
            translate([4.0, 38.0, F]) cube([30.0, 2.0, 4.0]);
            // ---- ENV locator rail ----
            translate([48.0, 38.0, F]) cube([30.0, 2.0, 4.0]);
            // ---- CO2L locator rails ----
            translate([48.0,  6.0, F]) cube([44.0, 2.0, 4.0]);
            translate([48.0, 32.0, F]) cube([44.0, 2.0, 3.0]);

            // ---- cable channel: three low posts, cables tuck either side of them ----
            for (y = [18.0, 46.0])
                translate([40.0, y, F]) cube([2.0, 2.0, 8.0]);
            // short guide wall on the floor of the channel, clear of every socket face
            translate([39.0, 4.0, F]) cube([2.0, 32.0, 3.0]);
            // ---- cable store: tie-off posts in the open floor under the hub ----
            //      coil the spare cable and the CO2L slack around these
            for (x = [8.0, 22.0])
                for (y = [10.0, 16.0])
                    translate([x, y, F]) cube([2.0, 2.0, 8.0]);
        }

        // ---- hub input plug exits through the left wall, aligned with the MCU pod cutout ----
        translate([-0.5, 49.0, 5.5]) cube([3.0, 12.0, 10.0]);

        // ---- airflow: right wall beside both sensors ----
        for (y = [42, 47, 52, 57, 62])
            translate([PW-2.6, y, 5.0]) cube([3.0, 3.0, 13.0]);
        for (y = [10, 15, 20, 25, 30])
            translate([PW-2.6, y, 5.0]) cube([3.0, 3.0, 13.0]);

        // ---- airflow: top wall above ENV, bottom wall below CO2L ----
        for (x = [50, 56, 62, 68, 74]) {
            translate([x, PL-2.5, 5.0]) cube([3.0, 4.5, 13.0]);
            translate([x, -2.0, 5.0])   cube([3.0, 4.5, 13.0]);
        }
        // CO2L also vents along the bottom wall further right
        for (x = [80, 86, 90])
            translate([x, -2.0, 5.0]) cube([3.0, 4.5, 13.0]);

        // ---- vents in the top face over the two sensors are in the lid ----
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
        // vents over ENV
        for (x = [50, 56, 62, 68, 74])
            translate([x, 41.0, -0.5]) cube([3.0, 22.0, 6.0]);
        // vents over CO2L
        for (x = [50, 56, 62, 68, 74, 80, 86])
            translate([x, 9.0, -0.5]) cube([3.0, 22.0, 6.0]);
        // small vents over the channel
        for (y = [16, 30, 44, 58])
            translate([37.0, y, -0.5]) cube([4.0, 3.0, 6.0]);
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
        translate([28.6, 19.6, -0.5]) cube([2.8, 28.8, 6.0]);
        translate([5.5, 8.0, -0.5]) cube([18.0, 36.0, 6.0]);
    }
}

sensor_hub_pod_base();
