// v4 — hub rotated 90° so its ports face the stick and the sensors,
//      sensors kept in-line (they cannot rotate inside a 64 mm-wide pod),
//      plus a dedicated 12 mm cable channel between the hub and the sensors.
//
// Layout (top view, X right, Y up):
//   x  2..34   hub, rotated CW: input faces −X (stick side), 3 outputs face +X
//   x 34..46   cable channel (corridor down the whole pod)
//   x 48..74   sensors, sockets facing each other across an 18 mm manifold
//
// Print: 0.2 mm layers, no supports, lids upside down.

PW = 76;  PL = 104; PH = 22;          // sensor/hub pod
W  = 2;   F  = 2;                     // wall, floor

// unit envelopes (for reference)
//  hub   32 (X) × 24 (Y) × 10.8   at x 2..34, y 46..70
//  CO2L  24 (X) × 48 (Y) × 16     at x 48..72, y 4..52, socket +Y
//  ENV   24 (X) × 32 (Y) × 8      at x 48..72, y 70..102, socket −Y

module sensor_hub_pod_base() {
    difference() {
        union() {
            // shell
            difference() {
                cube([PW, PL, PH]);
                translate([W, W, F]) cube([PW-2*W, PL-2*W, PH]);
            }
            // ---- T-rail cleat on the left wall (unchanged, y 20..48) ----
            translate([-1.2, 23.0, 3.0]) cube([1.2, 22.0, 16.0]);
            translate([-2.4, 20.0, 3.0]) cube([1.2, 28.0, 16.0]);

            // ---- hub locator rails: abut the hub's Y faces, clear of both socket ends ----
            translate([4.0, 44.0, F]) cube([30.0, 2.0, 4.0]);
            translate([4.0, 70.0, F]) cube([30.0, 2.0, 4.0]);

            // ---- channel guide rail: low, so cables drape over it into the sensor bay ----
            translate([46.0, 2.0, F]) cube([2.0, PL-4, 4.0]);   // butts into both end-stops
            // tuck posts inside the channel — cable pressed between post and wall
            for (y = [16, 44, 80])   // clear of the two pass-through cuts at y 50..55 / 66..72
                translate([44.0, y, F]) cube([3.0, 2.0, 8.0]);   // overlaps the rail by 1 mm

            // ---- sensor end-stops: only at the end AWAY from each socket ----
            //     X is already constrained by the right wall and the channel rail;
            //     separate lips there only created a non-manifold T-junction.
            translate([46.0,  2.0, F]) cube([28.0, 2.0, 4.0]);   // behind CO2L
            translate([46.0, 100.0, F]) cube([28.0, 2.0, 4.0]);  // behind ENV
        }

        // ---- hub input plug passes out through the left wall ----
        //     aligned with the MCU pod's Grove cutout (y 50.6..54.1)
        translate([-0.5, 52.0, 5.5]) cube([3.0, 12.0, 10.0]);

        // ---- airflow: right wall beside each sensor ----
        for (y = [8, 15, 22, 29, 36, 43])
            translate([PW-2.6, y, 5.0]) cube([3.0, 3.0, 13.0]);
        for (y = [74, 81, 88, 95])
            translate([PW-2.6, y, 5.0]) cube([3.0, 4.0, 13.0]);

        // ---- airflow: top wall above ENV, bottom wall below CO2L ----
        for (x = [50, 56, 62, 68]) {
            translate([x, PL-2.5, 5.0]) cube([3.0, 4.5, 13.0]);  // through the top wall (clears the end-stop)
            translate([x, -1.5, 5.0])   cube([3.0, 4.0, 13.0]);   // through the bottom wall
        }

        // ---- two cable pass-throughs from the channel into the sensor bay ----
        translate([45.8, 50.0, 2.0]) cube([4.4, 5.0, 12.0]);  // -> CO2L manifold
        translate([45.8, 66.0, 2.0]) cube([4.4, 6.0, 12.0]);  // -> ENV manifold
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
        // vent slots over the sensors
        for (x = [52, 58, 64, 70]) {
            translate([x, 8.0,  -0.5]) cube([3.0, 40.0, 6.0]);
            translate([x, 74.0, -0.5]) cube([3.0, 24.0, 6.0]);
        }
        // small vents over the channel so trapped air can leave
        for (y = [20, 44, 68, 92])
            translate([38.0, y, -0.5]) cube([4.0, 3.0, 6.0]);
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
