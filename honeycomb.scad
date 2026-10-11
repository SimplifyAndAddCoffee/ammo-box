//required special variables: 
$print_wall_thickness = 0.4;

/**
  Generates a honeycomb hole pattern.
 
  @param length -- The length of the area to fill with the honeycomb pattern.
  @param width -- The width of the area to fill with the honeycomb pattern.
  @param depth -- The depth of the area to fill with the honeycomb pattern.
  @param edge_length -- The length of each edge of the hexagon.
  @param wall_count -- (optional) how many walls thick the pattern should be (default=2)
  @param wall_thickness -- (optional) Use this if you want to override the wall thickness calculation and set it explicitly. Not required otherwise.
  @param tolerance -- (optional) how much extra height to add to prevent rendering issues (default=0.01).
 */

module honeycomb_pattern(
    width=undef,
    depth=undef,
    height=undef,
    edge_length=4,
    wall_count=2,
    wall_thickness=undef,
    tolerance=0.01
    ) {
        
    // Check required parameters
    if (is_undef(width) || is_undef(depth) || is_undef(height)) {
        echo("Error: honeycomb_pattern() module requires width, depth, and height parameters.");
    }
        
    //calculate values
    gap = is_undef(wall_thickness) ? $print_wall_thickness * wall_count : wall_thickness;
    hex_width = 2 * edge_length;
    hex_depth = edge_length * sqrt(3);
    x_spacing = hex_width + edge_length + 2 * gap * cos(30);
    y_spacing = (hex_depth + gap) / 2;
    row_offset = x_spacing / 2;

    // Calculate number of rows and columns (at least 1 if area fits)
    raw_rows = floor((depth - hex_depth) / y_spacing) + 1;
    raw_cols = floor((width - hex_width - (raw_rows > 1 ? row_offset : 0)) / x_spacing) + 1;
    num_rows = max(0, raw_rows);
    num_cols = max(0, raw_cols);

    // Calculate total width and depth of honeycomb pattern
    total_width = (num_cols > 0) ? ((num_cols - 1) * x_spacing + hex_width + (num_rows > 1 ? row_offset : 0)) : 0;
    total_depth = (num_rows > 0) ? ((num_rows - 1) * y_spacing + hex_depth) : 0;

    // Calculate x and y offsets to center honeycomb pattern symmetrically
    x_offset = (width - total_width) / 2;
    y_offset = (depth - total_depth) / 2;
        
    if (num_rows > 0 && num_cols > 0) {
        for (row = [0 : num_rows - 1]) {
            for (col = [0 : num_cols - 1]) {
                x_pos = col * x_spacing + (row % 2 == 0 ? 0 : row_offset) + x_offset + edge_length;
                y_pos = row * y_spacing + hex_depth / 2 + y_offset;
                
                translate([x_pos, y_pos, -tolerance]) {
                    cylinder(h = height + 2 * tolerance, r = edge_length, $fn = 6);
                }
            }
        }
    }
}

 
// Example usage:

difference(){
    cube([50,50,5]);
    honeycomb_pattern(50,50,5);
}
translate([-56,0,0]){
    difference(){
        cube([50,50,5]);
        translate([-20,-20,0])
            honeycomb_pattern(80,80,5,wall_count=5);
    }
}
translate([0,-51,0]){
  honeycomb_pattern(60,50,15,edge_length=5, wall_thickness=3);
}
translate([-51,-51,0]){
    difference(){
        translate([25,25,0])cylinder(d=50,h=2,center=false);
        intersection(){
            translate([25,25,-0.5])cylinder(d=48,h=3,center=false);
            translate([-20,-20])honeycomb_pattern(80,80,2,edge_length=1.5,wall_count=1);
        }
    }
}