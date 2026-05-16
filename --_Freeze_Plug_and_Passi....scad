// Freeze Plug and Passive Drain Tank Assembly Parameters

// Drain Tank Parameters
tank_bottom_radius = 200;
tank_top_radius = 100;
tank_height = 300;
tank_wall_thickness = 10;
tank_top_opening_radius = 30;

// Tank Fins Parameters
num_cooling_fins = 8;
fin_thickness = 10;
fin_protrusion = 40;

// Legs Parameters
num_tank_legs = 4;
tank_leg_radius = 15;
tank_leg_height = 100;

// Freeze Plug & Sleeve Parameters
freeze_plug_radius = 25;
freeze_plug_height = 100;
sleeve_outer_radius = 35;
sleeve_height = 120;
num_heat_pipes = 4;
heat_pipe_port_radius = 5;
heat_pipe_distance_from_top = 40;

// Color Parameters
frozen_salt_color = "#E0E0E0";       // Pale gray for frozen salt
tank_assembly_color = "#4F4F4F";     // Dark gray for drain tank
sleeve_metal_color = "#8A939E";      // Metallic gray for sleeve

$fn = 120;

msr_emergency_drain_assembly();

module msr_emergency_drain_assembly() {
    // 1. Storage Tank Legs
    color(tank_assembly_color)
    for(i = [0 : num_tank_legs - 1]) {
        rotate([0, 0, i * (360 / num_tank_legs)])
        translate([tank_bottom_radius - tank_leg_radius, 0, 0])
        cylinder(r = tank_leg_radius, h = tank_leg_height);
    }
    
    // 2. Main Drain Tank Body
    translate([0, 0, tank_leg_height]) {
        color(tank_assembly_color)
        difference() {
            // Main Outer Conical Frustum
            cylinder(r1 = tank_bottom_radius, r2 = tank_top_radius, h = tank_height);
            
            // Hollow Core
            translate([0, 0, tank_wall_thickness])
            cylinder(
                r1 = tank_bottom_radius - tank_wall_thickness, 
                r2 = tank_top_radius - tank_wall_thickness, 
                h = tank_height - (2 * tank_wall_thickness)
            );
            
            // Top Inlet Port connected to the freeze plug
            translate([0, 0, tank_height - tank_wall_thickness - 1])
            cylinder(r = tank_top_opening_radius, h = tank_wall_thickness + 2);
        }
        
        // Vertical Cooling Fins
        color(tank_assembly_color)
        for(i = [0 : num_cooling_fins - 1]) {
            rotate([0, 0, i * (360 / num_cooling_fins)])
            rotate([90, 0, 0])
            linear_extrude(height = fin_thickness, center = true)
            polygon([
                [tank_bottom_radius - 1, 0],
                [tank_bottom_radius + fin_protrusion, 0],
                [tank_top_radius + fin_protrusion, tank_height],
                [tank_top_radius - 1, tank_height]
            ]);
        }
    }
    
    // 3. Freeze Plug Sleeve and Frozen Salt Assembly
    translate([0, 0, tank_leg_height + tank_height]) {
        
        // Structural Outer Sleeve
        color(sleeve_metal_color)
        difference() {
            cylinder(r = sleeve_outer_radius, h = sleeve_height);
            
            // Internal Bore matching the salt plug diameter
            translate([0, 0, -1])
            cylinder(r = freeze_plug_radius, h = sleeve_height + 2);
            
            // Heat Pipe Ports pierced through the sleeve wall
            for(i = [0 : num_heat_pipes - 1]) {
                rotate([0, 0, i * (360 / num_heat_pipes)])
                translate([freeze_plug_radius - 1, 0, sleeve_height - heat_pipe_distance_from_top])
                rotate([0, 90, 0])
                cylinder(r = heat_pipe_port_radius, h = (sleeve_outer_radius - freeze_plug_radius) + 2);
            }
        }
        
        // Pale Gray Frozen Salt Plug Volume
        // Resting flush inside the upper portion of the sleeve to meet up with reactor drain port
        color(frozen_salt_color)
        translate([0, 0, sleeve_height - freeze_plug_height])
        cylinder(r = freeze_plug_radius, h = freeze_plug_height);
    }
}