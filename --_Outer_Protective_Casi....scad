// Outer Protective Casing and Support Frame Parameters

// Main Casing
casing_inner_radius = 585;          // 1170mm inner diameter
casing_outer_radius = 595;          // 1190mm outer diameter
casing_total_height = 700;
casing_wall_thickness = 10;
top_plate_thickness = 15;

// Bottom Support Ring
support_ring_outer_radius = 650;    // 1300mm outer diameter
support_ring_height = 50;
support_ring_flange_width = 60;     // 60mm wide flange

// Access Panels
num_access_panels = 4;
panel_width = 200;
panel_height = 300;
panel_z_center = 350;
panel_recess_margin = 3;            // 3mm recessed border
bolt_hole_radius = 4;               // 8mm bolt holes
bolt_corner_margin = 15;            // inset distance for corner bolts

// Top Plate Features
lifting_eye_base_radius = 30;       // 60mm diameter base footprint
lifting_eye_base_thickness = 20;
lifting_eye_ring_major_r = 25;      // Ring path radius -> outer 60, inner 40
lifting_eye_ring_minor_r = 5;       // 10mm rod diameter
num_vent_holes = 4;
vent_hole_radius = 20;              // 40mm diameter
vent_hole_distance = 400;           // 400mm from center

// External Cooling Fin Arrays
num_fin_arrays = 4;
fins_per_array = 10;
fin_thickness = 5;                  // Tangential width
fin_tall = 60;                      // Vertical height
fin_deep = 80;                      // Radial protrusion
fin_z_spacing = 65;

// Appearance
structural_steel_color = "#3A3E42"; // Dark matte gray

$fn = 150;

// Derived calculation variables to prevent inline parser evaluation issues
panel_border_width = panel_width + (2 * panel_recess_margin);
panel_border_height = panel_height + (2 * panel_recess_margin);
bolt_pos_x = (panel_width / 2) - bolt_corner_margin;
bolt_pos_z = (panel_height / 2) - bolt_corner_margin;
fin_radial_center = casing_outer_radius + (fin_deep / 2) - 1;
fin_z_start = (casing_total_height - ((fins_per_array - 1) * fin_z_spacing)) / 2;
lifting_eye_z_center = casing_total_height + lifting_eye_base_thickness + lifting_eye_ring_major_r;
internal_cavity_height = casing_total_height - top_plate_thickness + 1;
vent_hole_z_pos = casing_total_height - top_plate_thickness - 1;
fin_deep_offset = fin_deep + 2;

msr_outer_protective_casing();

module msr_outer_protective_casing() {
    color(structural_steel_color)
    difference() {
        
        // --- ADDITIVE GEOMETRY ---
        union() {
            // Main solid cylindrical shell
            cylinder(r = casing_outer_radius, h = casing_total_height);
            
            // Bottom Support Ring (Flange)
            cylinder(r = support_ring_outer_radius, h = support_ring_height);
            
            // Central Lifting Eye Block
            translate([0, 0, casing_total_height])
            cylinder(r = lifting_eye_base_radius, h = lifting_eye_base_thickness);
            
            // Central Lifting Eye Ring (Upright)
            translate([0, 0, lifting_eye_z_center])
            rotate([90, 0, 0])
            torus(lifting_eye_ring_major_r, lifting_eye_ring_minor_r);
            
            // Fin Arrays
            for(i = [0 : num_fin_arrays - 1]) {
                rotate([0, 0, 45 + (i * (360 / num_fin_arrays))])
                union() {
                    for(j = [0 : fins_per_array - 1]) {
                        translate([fin_radial_center, 0, fin_z_start + (j * fin_z_spacing)])
                        cube([fin_deep_offset, fin_thickness, fin_tall], center = true);
                    }
                }
            }
        }
        
        // --- SUBTRACTIVE GEOMETRY ---
        union() {
            // Main Internal Cavity (Stops just beneath the solid 15mm top plate)
            translate([0, 0, -1])
            cylinder(r = casing_inner_radius, h = internal_cavity_height);
            
            // Access Panels and Borders
            for(i = [0 : num_access_panels - 1]) {
                rotate([0, 0, i * (360 / num_access_panels)])
                translate([casing_outer_radius, 0, panel_z_center])
                union() {
                    
                    // Cut the 3mm recessed border outline around the panel
                    difference() {
                        cube([40, panel_border_width, panel_border_height], center = true);
                        cube([42, panel_width, panel_height], center = true);
                    }
                    
                    // Corner Bolt Hole cutouts on the panel
                    for(px = [-1 : 2 : 1]) {
                        for(pz = [-1 : 2 : 1]) {
                            translate([0, px * bolt_pos_x, pz * bolt_pos_z])
                            rotate([0, 90, 0])
                            cylinder(r = bolt_hole_radius, h = 40, center = true);
                        }
                    }
                }
            }
            
            // Top Plate Vent Holes
            for(i = [0 : num_vent_holes - 1]) {
                rotate([0, 0, i * (360 / num_vent_holes)])
                translate([vent_hole_distance, 0, vent_hole_z_pos])
                cylinder(r = vent_hole_radius, h = top_plate_thickness + 2);
            }
        }
    }
}

module torus(r_major, r_minor) {
    rotate_extrude()
    translate([r_major, 0, 0])
    circle(r = r_minor);
}