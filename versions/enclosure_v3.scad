// FIXED: M5StickS3 + ENV Pro + CO2L + 1-to-3 Hub air-quality monitor enclosure
// Changes vs original are marked with "FIX:".

module sensor_hub_pod_base() {
    difference() {
        union() {
            difference() {
                cube([64.0, 88.0, 22.0]);
                translate([2.0, 2.0, 2.0]) cube([60.0, 84.0, 22.0]);
            }
            // Slide-on T-rail cleat on left wall (back to the centred position)
            translate([-1.2, 23.0, 3.0]) cube([1.2, 22.0, 16.0]); // stem
            translate([-2.4, 20.0, 3.0]) cube([1.2, 28.0, 16.0]);  // head
            // Center vertical divider
            translate([32.4, 2.0, 2.0]) cube([1.6, 84.0, 13.5]);
            // Right sensor divider (CO2L vs ENV Pro)
            translate([34.0, 51.2, 2.0]) cube([28.0, 1.6, 13.5]);
            // 1-to-3 HUB locator ribs
            translate([28.4, 44.0, 2.0]) cube([1.6, 33.0, 10.0]);
            translate([4.0, 42.0, 2.0])  cube([6.0, 2.0, 10.0]);
            translate([22.0, 42.0, 2.0]) cube([8.0, 2.0, 10.0]);
        }
        // External MCU Grove cable entry cutout (moved up to meet the rotated stick's port)
        translate([-0.5, 52.0, 5.5]) cube([3.0, 14.0, 10.0]);
        // Internal Grove cable slots  (FIX: widened to 14 for the 12.5 mm HY2.0 plug)
        translate([32.0, 54.0, 5.0]) cube([2.4, 14.0, 10.5]); // Hub -> ENV Pro
        translate([32.0, 12.0, 5.0]) cube([2.4, 14.0, 10.5]); // Hub -> CO2L
        // CO2L airflow slots
        for (y = [7, 14, 21, 28, 35, 42])
            translate([61.5, y, 5.0]) cube([3.0, 3.0, 13.0]);
        // ENV Pro airflow slots
        for (y = [56, 63, 70, 77])
            translate([61.5, y, 5.0]) cube([3.0, 4.0, 13.0]);
        // Top cross-vent slots
        for (x = [38, 45, 52])
            translate([x, 85.5, 5.0]) cube([3.0, 3.0, 13.0]);
    }
}

module sensor_hub_pod_lid() {
    difference() {
        union() {
            cube([64.0, 88.0, 2.0]);
            translate([2.25, 2.25, 2.0])
                difference() {
                    cube([59.5, 83.5, 2.8]);
                    translate([1.75, 1.75, -0.1]) cube([56.0, 80.0, 3.0]);
                }
        }
        for (x = [36, 42, 48, 54]) {
            translate([x, 56.0, -0.5]) cube([3.0, 25.0, 6.0]);
            translate([x, 7.0, -0.5])  cube([3.0, 18.0, 6.0]);
            translate([x, 29.0, -0.5]) cube([3.0, 18.0, 6.0]);
        }
    }
}

module sticks3_mcu_pod_base() {
    difference() {
        union() {
            cube([31.4, 53.6, 22.0]);
            // FIX: floor riser lifts the 15 mm-tall stick so its screen sits at the lid.
            translate([2.0, 2.0, 2.0]) cube([25.2, 49.2, 3.0]);
        }
        // FIX: cavity only 17 deep (z 5..22) so the riser below it survives.
        translate([2.0, 2.0, 5.0]) cube([25.2, 49.2, 17.0]);
        // Matching Female T-Slot receiver (centred again — BtnB moved to the other wall)
        translate([28.6, 19.6, 3.0]) cube([1.4, 28.8, 20.0]);  // channel
        translate([30.0, 22.6, 3.0]) cube([2.0, 22.8, 20.0]); // neck
        // Stick is rotated 180 deg in the pocket so BtnB faces the free (left) wall.
        // Connectors therefore sit at the TOP end (y = 53.6 side).
        translate([4.5, 50.6, 6.0]) cube([10.0, 3.5, 9.0]);   // USB-C (left)
        translate([15.5, 50.6, 6.0]) cube([11.0, 3.5, 9.0]);  // Grove  (right)
        // BtnB access — LEFT wall, the side away from the hub. y 3..14 covers the
        // button with margin for the 180 deg rotation (device-local top -> pod y~4..10).
        translate([-0.5, 3.0, 6.0]) cube([3.0, 11.0, 9.0]);
    }
}

module sticks3_mcu_pod_lid() {
    difference() {
        union() {
            // FIX: full-width lid (was 29.2, leaving the T-slot wall exposed)
            cube([31.4, 53.6, 2.0]);
            // FIX: shallower rim (1.2) so it clears the riser-raised screen
            translate([2.25, 2.25, 2.0])
                difference() {
                    cube([24.7, 48.7, 1.2]);
                    translate([1.55, 1.55, -0.1]) cube([21.6, 45.6, 2.0]);
                }
        }
        // FIX: notch over the T-slot mouth so the rail still slides in from above
        translate([28.6, 19.6, -0.5]) cube([2.8, 28.8, 6.0]);
        // Screen window
        translate([5.5, 8.0, -0.5]) cube([18.0, 36.0, 6.0]);
    }
}

// Uncomment one at a time to export individual STLs:
sensor_hub_pod_base();
translate([72, 0, 0]) sensor_hub_pod_lid();
translate([-42, 0, 0]) sticks3_mcu_pod_base();
translate([-80, 0, 0]) sticks3_mcu_pod_lid();
