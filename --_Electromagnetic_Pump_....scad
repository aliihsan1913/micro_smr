// Electromagnetic Pump Unit and Primary Pipe Loop Parameters

// Pump Unit Parameters
pump_length = 300;
pump_width = 150;

// Magnet Housings
magnet_housing_width_x = 60;
magnet_housing_width_y = 60;
magnet_housing_height = 150;

// Electrodes
electrode_width_x = 40;
electrode_thickness_y = 10;
electrode_height = 150;

// Mounting Bolts
bolt_hole_radius = 4;
bolt_distance_from_corner = 20;
bolt_hole_depth = 20;

// Pipe Loop Parameters
pipe_outer_radius = 14.5;       // 29mm outer diameter
pipe_inner_radius = 11.5;       // 23mm inner diameter bore
pipe_vertical_drop = 40;
pipe_horizontal_extension = 200;
pipe_bend_radius = 30;
pipe_total_visible_length = 400;

// Colors
pump_body_color = "#3A3F44";    // Dark gunmetal gray
pipe_loop_color = "Silver";     // Metallic silver

$fn = 100;

// Central Assembly
msr_em_pump_assembly();

module msr_em_pump_assembly() {
    difference() {
        // --- ADDITIVE BODIES ---
        union() {
            // Pump Outer Solid
            color(pump_body_color)
            pump_outer_bodies();
            
            // Pipe Loops Outer Shells
            color(pipe_loop_color) {
                pipe_cluster_solid(pipe_outer_radius, is_top = false);
                pipe_cluster_solid(pipe_outer_radius, is_top = true);
            }
        }
        
        // --- SUBTRACTIVE VOIDS ---
        union() {
            // Internal Flow Channels (hollowing out the pipes)
            pipe_cluster_solid(pipe_inner_radius, is_top = false);
            pipe_cluster_solid(pipe_inner_radius, is_top = true);
            
            // Pump internal bore and drilled holes
            pump_cutouts();
        }
    }
}

// --------------------------------------------------------
// GEOMETRY MODULES
// --------------------------------------------------------

module pump_outer_bodies() {
    // Main Square Body Block
    translate([0, 0, pump_length / 2])
    cube([pump_width, pump_width, pump_length], center = true);
    
    // Magnet Housing Blocks (Opposite sides along X axis)
    translate([pump_width / 2 + magnet_housing_width_x / 2, 0, pump_length / 2])
    cube([magnet_housing_width_x, magnet_housing_width_y, magnet_housing_height], center = true);
    
    translate([-(pump_width / 2 + magnet_housing_width_x / 2), 0, pump_length / 2])
    cube([magnet_housing_width_x, magnet_housing_width_y, magnet_housing_height], center = true);

    // Electrode Plates (Remaining opposite sides along Y axis)
    translate([0, pump_width / 2 + electrode_thickness_y / 2, pump_length / 2])
    cube([electrode_width_x, electrode_thickness_y, electrode_height], center = true);
    
    translate([0, -(pump_width / 2 + electrode_thickness_y / 2), pump_length / 2])
    cube([electrode_width_x, electrode_thickness_y, electrode_height], center = true);
}

module pump_cutouts() {
    // Central Flow Bore Clearance (Pierces straight right through the solid caps and merged pipe connections)
    translate([0, 0, -5])
    cylinder(r = pipe_inner_radius, h = pump_length + 10);
    
    // Bottom Face Mounting Bolt Holes
    bolt_offset = (pump_width / 2) - bolt_distance_from_corner;
    for(x_sign = [-1, 1]) {
        for(y_sign = [-1, 1]) {
            translate([x_sign * bolt_offset, y_sign * bolt_offset, -1])
            cylinder(r = bolt_hole_radius, h = bolt_hole_depth + 1);
        }
    }
}

// Generates the solid shape for four symmetric pipes
module pipe_cluster_solid(fluid_radius, is_top = false) {
    bend_arc = (PI / 2) * pipe_bend_radius;
    l3_calc = pipe_total_visible_length - (pipe_vertical_drop + pipe_horizontal_extension + 2 * bend_arc);
    l3_actual = (l3_calc > 0) ? l3_calc : 20; // Fallback to avoid inverted length
    
    for(i = [0 : 3]) {
        rotate([0, 0, i * 90]) {
            if (is_top) {
                // Outlets mirror upward from the top of the pump
                translate([0, 0, pump_length])
                scale([1, 1, -1])
                single_pipe_solid(fluid_radius, pipe_vertical_drop, pipe_horizontal_extension, l3_actual, pipe_bend_radius);
            } else {
                // Inlets drop downward from the bottom of the pump
                single_pipe_solid(fluid_radius, pipe_vertical_drop, pipe_horizontal_extension, l3_actual, pipe_bend_radius);
            }
        }
    }
}

// Traces a single contiguous solid pipe branch accurately via spheres and hulls
module single_pipe_solid(r_pipe, l1, l2, l3, bend_r) {
    // 1. Initial downward vertical dropout
    hull() {
        translate([0, 0, 0]) sphere(r = r_pipe);
        translate([0, 0, -l1]) sphere(r = r_pipe);
    }
    
    // 2. Elbow transitioning from Z- downward to X+ outward
    spherical_bend(bend_r, r_pipe, 180, 270, [bend_r, 0, -l1]);
    
    // 3. Horizontal segment outward
    hull() {
        translate([bend_r, 0, -l1 - bend_r]) sphere(r = r_pipe);
        translate([bend_r + l2, 0, -l1 - bend_r]) sphere(r = r_pipe);
    }
    
    // 4. Elbow transitioning from X+ outward back to Z- downward
    spherical_bend(bend_r, r_pipe, 90, 0, [bend_r + l2, 0, -l1 - 2 * bend_r]);
    
    // 5. Final vertical drop
    hull() {
        translate([bend_r + l2 + bend_r, 0, -l1 - 2 * bend_r]) sphere(r = r_pipe);
        translate([bend_r + l2 + bend_r, 0, -l1 - 2 * bend_r - l3]) sphere(r = r_pipe);
    }
}

// Sweeps a sphere to form a perfectly seamless curved elbow segment
module spherical_bend(r_bend, r_pipe, a_start, a_end, center_pt) {
    steps = 15;
    da = (a_end - a_start) / steps;
    
    for(i = [0 : steps - 1]) {
        hull() {
            translate([
                center_pt[0] + r_bend * cos(a_start + i * da),
                center_pt[1],
                center_pt[2] + r_bend * sin(a_start + i * da)
            ]) sphere(r = r_pipe);
            
            translate([
                center_pt[0] + r_bend * cos(a_start + (i + 1) * da),
                center_pt[1],
                center_pt[2] + r_bend * sin(a_start + (i + 1) * da)
            ]) sphere(r = r_pipe);
        }
    }
}