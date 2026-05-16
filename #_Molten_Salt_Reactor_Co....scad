// Reactor Core Vessel Parameters
vessel_inner_radius = 245;
vessel_height = 370;
vessel_wall_thickness = 3;

// Fuel Channels
num_fuel_channels = 12;
fuel_channel_radius = 10;
fuel_channel_ring_radius = 150;
fuel_channel_sleeve_thickness = 3;

// Top Flange
top_flange_width = 50;
top_flange_thickness = 10;
num_flange_bolt_holes = 8;
flange_bolt_hole_radius = 5;

// Drain Port & Freeze Plug
drain_port_radius = 20;
freeze_plug_depth = 50;
freeze_plug_radius = 25;

// Inlet Nozzles
num_inlet_nozzles = 4;
inlet_nozzle_inner_radius = 11.5;
inlet_nozzle_wall_thickness = 3;
inlet_distance_from_bottom = 100;

// Outlet Nozzles
num_outlet_nozzles = 4;
outlet_nozzle_inner_radius = 11.5;
outlet_nozzle_wall_thickness = 3;
outlet_distance_from_top = 100;

nozzle_protrusion_length = 60;

// Model Orientation
rotation_x = 0;
rotation_y = 0;
rotation_z = 0;

// Colors
vessel_body_color = "Silver";
flange_color = "LightSlateGray";
channel_color = "DimGray";
nozzle_color = "Gainsboro";
port_color = "DarkGray";

$fn = 120;

// Shift the component up so the freeze plug rests flat on z=0 plane
translate([0, 0, freeze_plug_depth])
rotate([rotation_x, rotation_y, rotation_z])
msr_core_vessel();

module msr_core_vessel() {
    outer_radius = vessel_inner_radius + vessel_wall_thickness;
    flange_outer_radius = outer_radius + top_flange_width;
    
    difference() {
        union() {
            // Main Hollow Vessel Shell
            color(vessel_body_color)
            difference() {
                cylinder(r = outer_radius, h = vessel_height);
                translate([0, 0, vessel_wall_thickness])
                cylinder(r = vessel_inner_radius, h = vessel_height - 2 * vessel_wall_thickness);
            }

            // Top Flange Rim
            color(flange_color)
            translate([0, 0, vessel_height - top_flange_thickness])
            difference() {
                cylinder(r = flange_outer_radius, h = top_flange_thickness);
                translate([0, 0, -0.1])
                cylinder(r = outer_radius - 0.1, h = top_flange_thickness + 0.2);
            }

            // Bottom Freeze Plug Socket
            color(port_color)
            translate([0, 0, -freeze_plug_depth])
            cylinder(r = freeze_plug_radius, h = freeze_plug_depth + vessel_wall_thickness);

            // Inlet Nozzles
            color(nozzle_color)
            for(i = [0 : num_inlet_nozzles - 1]) {
                rotate([0, 0, i * (360 / num_inlet_nozzles)])
                translate([outer_radius - 1, 0, inlet_distance_from_bottom])
                rotate([0, 90, 0])
                cylinder(r = inlet_nozzle_inner_radius + inlet_nozzle_wall_thickness, h = nozzle_protrusion_length + 1);
            }

            // Outlet Nozzles
            color(nozzle_color)
            for(i = [0 : num_outlet_nozzles - 1]) {
                rotate([0, 0, i * (360 / num_outlet_nozzles)])
                translate([outer_radius - 1, 0, vessel_height - outlet_distance_from_top])
                rotate([0, 90, 0])
                cylinder(r = outlet_nozzle_inner_radius + outlet_nozzle_wall_thickness, h = nozzle_protrusion_length + 1);
            }

            // Internal Fuel Channel Sleeves
            color(channel_color)
            for(i = [0 : num_fuel_channels - 1]) {
                rotate([0, 0, i * (360 / num_fuel_channels)])
                translate([fuel_channel_ring_radius, 0, 0])
                cylinder(r = fuel_channel_radius + fuel_channel_sleeve_thickness, h = vessel_height);
            }
            
            // Central Channel Sleeve
            color(channel_color)
            cylinder(r = fuel_channel_radius + fuel_channel_sleeve_thickness, h = vessel_height);
        }

        // --- GLOBAL CUTOUTS ---
        
        // 1. Bottom Drain Port Hole
        translate([0, 0, -freeze_plug_depth - 1])
        cylinder(r = drain_port_radius, h = freeze_plug_depth + vessel_wall_thickness + 5);

        // 2. Fuel Channel Bores (Cutting through top/bottom plates and inner sleeves)
        for(i = [0 : num_fuel_channels - 1]) {
            rotate([0, 0, i * (360 / num_fuel_channels)])
            translate([fuel_channel_ring_radius, 0, -1])
            cylinder(r = fuel_channel_radius, h = vessel_height + 2);
        }
        
        // Central Fuel Channel Bore
        translate([0, 0, -1])
        cylinder(r = fuel_channel_radius, h = vessel_height + 2);

        // 3. Flange Bolt Holes
        for(i = [0 : num_flange_bolt_holes - 1]) {
            rotate([0, 0, i * (360 / num_flange_bolt_holes)])
            translate([outer_radius + top_flange_width / 2, 0, vessel_height - top_flange_thickness - 1])
            cylinder(r = flange_bolt_hole_radius, h = top_flange_thickness + 2);
        }

        // 4. Inlet Nozzle Inner Bores
        for(i = [0 : num_inlet_nozzles - 1]) {
            rotate([0, 0, i * (360 / num_inlet_nozzles)])
            translate([vessel_inner_radius - 5, 0, inlet_distance_from_bottom])
            rotate([0, 90, 0])
            cylinder(r = inlet_nozzle_inner_radius, h = outer_radius + nozzle_protrusion_length + 10);
        }

        // 5. Outlet Nozzle Inner Bores
        for(i = [0 : num_outlet_nozzles - 1]) {
            rotate([0, 0, i * (360 / num_outlet_nozzles)])
            translate([vessel_inner_radius - 5, 0, vessel_height - outlet_distance_from_top])
            rotate([0, 90, 0])
            cylinder(r = outlet_nozzle_inner_radius, h = outer_radius + nozzle_protrusion_length + 10);
        }
    }
}