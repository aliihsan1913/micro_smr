// Graphite Neutron Reflector Parameters
reflector_inner_radius = 251;         // 502mm inner diameter (slides over core vessel with 2mm clearance)
reflector_outer_radius = 401;         // 802mm outer diameter (150mm wall thickness)
reflector_total_height = 520;         // Core is 370mm; this covers it plus 75mm above & below
reflector_floor_thickness = 75;       // Forms the bottom extension below the core

// Cutout Dimensions
num_side_cutouts = 4;
nozzle_cutout_width = 30;
nozzle_cutout_height = 30;
inlet_cutout_distance_from_bottom = 100;
outlet_cutout_distance_from_top = 100;
drain_port_radius = 27.5;             // 55mm diameter for bottom center passthrough

// Appearance
graphite_color = "#353535";           // Dark gray nuclear graphite

$fn = 120;

graphite_neutron_reflector();

module graphite_neutron_reflector() {
    color(graphite_color)
    difference() {
        // Main solid cylindrical block
        cylinder(r = reflector_outer_radius, h = reflector_total_height);
        
        // Inner bore chamber (starts above the floor, open at the top)
        translate([0, 0, reflector_floor_thickness])
        cylinder(r = reflector_inner_radius, h = reflector_total_height);
        
        // Bottom center freeze plug drain passthrough
        translate([0, 0, -1])
        cylinder(r = drain_port_radius, h = reflector_floor_thickness + 2);
        
        // Inlet nozzle rectangular cutouts (centered 100mm from bottom)
        for(i = [0 : num_side_cutouts - 1]) {
            rotate([0, 0, i * (360 / num_side_cutouts)])
            translate([reflector_outer_radius / 2, 0, inlet_cutout_distance_from_bottom])
            cube([reflector_outer_radius + 50, nozzle_cutout_width, nozzle_cutout_height], center = true);
        }
        
        // Outlet nozzle rectangular cutouts (centered 100mm from top)
        for(i = [0 : num_side_cutouts - 1]) {
            rotate([0, 0, i * (360 / num_side_cutouts)])
            translate([reflector_outer_radius / 2, 0, reflector_total_height - outlet_cutout_distance_from_top])
            cube([reflector_outer_radius + 50, nozzle_cutout_width, nozzle_cutout_height], center = true);
        }
    }
}