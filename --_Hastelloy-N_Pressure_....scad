// Hastelloy-N Pressure Vessel Parameters
vessel_inner_radius = 405;             // 810mm inner diameter
vessel_wall_thickness = 20;
vessel_outer_radius = 425;             // 850mm outer diameter
vessel_total_height = 560;             // Total height of the containment shell
bottom_plate_thickness = 20;           // Bottom floor thickness (extends 20mm below reflector)

// Flange Parameters
flange_width = 40;
flange_thickness = 20;
num_flange_bolts = 16;
flange_bolt_hole_radius = 6;           // 12mm bolt holes

// Penetration / Nozzle Parameters
num_side_nozzles = 4;
nozzle_inner_radius = 17.5;            // 35mm inner diameter for pipes
nozzle_wall_thickness = 5;
nozzle_protrusion_length = 40;         // Welded sleeve outward extension
inlet_distance_from_bottom = 100;
outlet_distance_from_top = 100;
drain_port_radius = 30;                // 60mm diameter bottom footprint

// Appearance
vessel_metal_color = "#9AA0A6";        // Metallic silver-gray

$fn = 120;

msr_outer_containment_shell();

module msr_outer_containment_shell() {
    flange_outer_radius = vessel_outer_radius + flange_width;
    bolt_circle_radius = vessel_outer_radius + (flange_width / 2);
    
    color(vessel_metal_color)
    difference() {
        union() {
            // Main Cylindrical Vessel Shell
            cylinder(r = vessel_outer_radius, h = vessel_total_height);
            
            // Bottom Mounting Flange
            cylinder(r = flange_outer_radius, h = flange_thickness);
            
            // Top Mounting Flange
            translate([0, 0, vessel_total_height - flange_thickness])
            cylinder(r = flange_outer_radius, h = flange_thickness);
            
            // Welded Inlet Sleeves (Bottom)
            for(i = [0 : num_side_nozzles - 1]) {
                rotate([0, 0, i * (360 / num_side_nozzles)])
                translate([vessel_outer_radius - 1, 0, inlet_distance_from_bottom])
                rotate([0, 90, 0])
                cylinder(r = nozzle_inner_radius + nozzle_wall_thickness, h = nozzle_protrusion_length + 1);
            }
            
            // Welded Outlet Sleeves (Top)
            for(i = [0 : num_side_nozzles - 1]) {
                rotate([0, 0, i * (360 / num_side_nozzles)])
                translate([vessel_outer_radius - 1, 0, vessel_total_height - outlet_distance_from_top])
                rotate([0, 90, 0])
                cylinder(r = nozzle_inner_radius + nozzle_wall_thickness, h = nozzle_protrusion_length + 1);
            }
        }
        
        // --- CUTOUTS ---
        
        // 1. Main Inner Cavity (Leaves the solid bottom plate)
        translate([0, 0, bottom_plate_thickness])
        cylinder(r = vessel_inner_radius, h = vessel_total_height);
        
        // 2. Bottom Center Drain / Freeze Plug Penetration
        translate([0, 0, -1])
        cylinder(r = drain_port_radius, h = bottom_plate_thickness + 2);
        
        // 3. Bottom Flange Bolt Holes
        for(i = [0 : num_flange_bolts - 1]) {
            rotate([0, 0, i * (360 / num_flange_bolts)])
            translate([bolt_circle_radius, 0, -1])
            cylinder(r = flange_bolt_hole_radius, h = flange_thickness + 2);
        }
        
        // 4. Top Flange Bolt Holes
        for(i = [0 : num_flange_bolts - 1]) {
            rotate([0, 0, i * (360 / num_flange_bolts)])
            translate([bolt_circle_radius, 0, vessel_total_height - flange_thickness - 1])
            cylinder(r = flange_bolt_hole_radius, h = flange_thickness + 2);
        }
        
        // 5. Inlet Nozzle Bores (Inner passing through shell and sleeve)
        for(i = [0 : num_side_nozzles - 1]) {
            rotate([0, 0, i * (360 / num_side_nozzles)])
            translate([vessel_inner_radius - 5, 0, inlet_distance_from_bottom])
            rotate([0, 90, 0])
            cylinder(r = nozzle_inner_radius, h = vessel_wall_thickness + nozzle_protrusion_length + 10);
        }
        
        // 6. Outlet Nozzle Bores
        for(i = [0 : num_side_nozzles - 1]) {
            rotate([0, 0, i * (360 / num_side_nozzles)])
            translate([vessel_inner_radius - 5, 0, vessel_total_height - outlet_distance_from_top])
            rotate([0, 90, 0])
            cylinder(r = nozzle_inner_radius, h = vessel_wall_thickness + nozzle_protrusion_length + 10);
        }
    }
}