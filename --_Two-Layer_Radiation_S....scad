// Alignment Parameters based on internal vessel
vessel_reference_height = 560;
    
// Layer 1: Borated Polyethylene (Inner Shield)
bpe_inner_radius = 430;
bpe_outer_radius = 530;
bpe_shield_height = 640;
bpe_bottom_extension = 40;

// Layer 2: Lead (Outer Shield)
lead_inner_radius = 531;
lead_outer_radius = 581;
lead_shield_height = 660;
lead_bottom_extension = 50;

// Features & Cutouts (Shared)
num_pipe_penetrations = 4;
pipe_cutout_width = 50;
pipe_cutout_height = 50;
pipe_cutout_z_bottom = 100;
pipe_cutout_z_top = vessel_reference_height - 100;
drain_pass_radius = 35;

// Appearance Colors
bpe_shield_color = "#FFFDD0";    // Off-white / cream color
lead_shield_color = "#4A525A";   // Dark blue-gray for lead

$fn = 150;

// Translate assembly upward so the lowest point rests exactly on Z = 0
translate([0, 0, lead_bottom_extension])
radiation_shield_assembly();

module radiation_shield_assembly() {
    // Inner Layer: Borated Polyethylene
    color(bpe_shield_color)
    difference() {
        // Main solid BPE cylinder
        translate([0, 0, -bpe_bottom_extension])
        cylinder(r = bpe_outer_radius, h = bpe_shield_height);
        
        // Internal cavity for reactor vessel (stops at BPE floor)
        cylinder(r = bpe_inner_radius, h = bpe_shield_height + 1);
        
        // Remove penetrations
        shared_shield_cutouts();
    }
    
    // Outer Layer: Lead Shield
    color(lead_shield_color)
    difference() {
        // Main solid Lead cylinder
        translate([0, 0, -lead_bottom_extension])
        cylinder(r = lead_outer_radius, h = lead_shield_height);
        
        // Internal cavity for BPE inner layer (stops at Lead floor)
        translate([0, 0, -bpe_bottom_extension])
        cylinder(r = lead_inner_radius, h = lead_shield_height + 1);
        
        // Remove penetrations
        shared_shield_cutouts();
    }
}

module shared_shield_cutouts() {
    cutout_depth = lead_outer_radius * 2 + 50;
    
    // Bottom side rectangular cutouts
    for(i = [0 : num_pipe_penetrations - 1]) {
        rotate([0, 0, i * (360 / num_pipe_penetrations)])
        translate([cutout_depth / 2, 0, pipe_cutout_z_bottom])
        cube([cutout_depth, pipe_cutout_width, pipe_cutout_height], center = true);
    }
    
    // Top side rectangular cutouts
    for(i = [0 : num_pipe_penetrations - 1]) {
        rotate([0, 0, i * (360 / num_pipe_penetrations)])
        translate([cutout_depth / 2, 0, pipe_cutout_z_top])
        cube([cutout_depth, pipe_cutout_width, pipe_cutout_height], center = true);
    }
    
    // Bottom center circular drain opening
    translate([0, 0, -lead_bottom_extension - 1])
    cylinder(r = drain_pass_radius, h = lead_bottom_extension + bpe_bottom_extension + 2);
}