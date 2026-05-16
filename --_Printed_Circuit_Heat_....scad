// Printed Circuit Heat Exchanger (PCHE) Parameters

// Main Block Dimensions
pche_block_size = 200;
pche_wall_thickness = 15;

// Port Dimensions
port_radius = 11.5;            // 23mm diameter
port_grid_offset = 60;         // 60mm from center (2x2 grid)

// Mounting Holes
mount_hole_radius = 5;         // 10mm diameter
mount_edge_margin = 20;        // 20mm from edge
mount_hole_depth = 20;

// Engraving
label_text = "PCHE - HOT/COLD";
ext_engrave_depth = 2;
text_size = 15;

// Color Appearance
pche_body_color = "#9BA4B5";   // Brushed steel gray

$fn = 100;

// Calculate internal cavity size based on wall thickness
internal_void_size = pche_block_size - (2 * pche_wall_thickness);
bolt_pos = (pche_block_size / 2) - mount_edge_margin;

// Shift up so it sits flush on the Z=0 plane
translate([0, 0, pche_block_size / 2])
pche_unit();

module pche_unit() {
    color(pche_body_color)
    difference() {
        // --- Solid Outer Block ---
        cube([pche_block_size, pche_block_size, pche_block_size], center = true);
        
        // --- Internal Void ---
        // (This hollows out the block to leave exact 15mm walls)
        cube([internal_void_size, internal_void_size, internal_void_size], center = true);
        
        // --- Hot Loop Ports (Left & Right Faces / X-Axis) ---
        // Cuts entirely through the X axis, creating Left (-X) Inlets and Right (+X) Outlets
        for(y = [-port_grid_offset, port_grid_offset]) {
            for(z = [-port_grid_offset, port_grid_offset]) {
                translate([0, y, z])
                rotate([0, 90, 0])
                cylinder(r = port_radius, h = pche_block_size + 2, center = true);
            }
        }
        
        // --- Cold Loop Ports (Front & Back Faces / Y-Axis) ---
        // Cuts entirely through the Y axis, creating Front (-Y) Inlets and Back (+Y) Outlets
        for(x = [-port_grid_offset, port_grid_offset]) {
            for(z = [-port_grid_offset, port_grid_offset]) {
                translate([x, 0, z])
                rotate([90, 0, 0])
                cylinder(r = port_radius, h = pche_block_size + 2, center = true);
            }
        }
        
        // --- Top Mounting Bolt Holes ---
        // 8 holes evenly spaced around perimeter, 20mm from edges
        for(pt = [
            [bolt_pos, bolt_pos], [-bolt_pos, bolt_pos], 
            [bolt_pos, -bolt_pos], [-bolt_pos, -bolt_pos],
            [0, bolt_pos], [0, -bolt_pos], 
            [bolt_pos, 0], [-bolt_pos, 0]
        ]) {
            translate([pt[0], pt[1], (pche_block_size / 2) - mount_hole_depth + 1])
            cylinder(r = mount_hole_radius, h = mount_hole_depth + 2);
        }
        
        // --- Top Surface Engraving ---
        translate([0, 0, (pche_block_size / 2) - ext_engrave_depth])
        linear_extrude(ext_engrave_depth + 1)
        text(
            label_text, 
            size = text_size, 
            font = "Arial:style=Bold", 
            halign = "center", 
            valign = "center"
        );
    }
}