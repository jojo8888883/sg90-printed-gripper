// 尾叉切除与方孔贯通。单位 mm。需要 upstream/GripperArm.STL。
original = "upstream/GripperArm.STL";
cut_y = 33.50;         // 尾叉根部的原始端面

/* [Hidden] */
pocket_left = 26.349916458129883;
pocket_width = 5;
pocket_bottom = 3;
pocket_height = 10;
chamber_near_y = 41;

difference() {
    intersection() {
        import(original, convexity=12);
        translate([-1,cut_y,-1]) cube([42,100-cut_y,18]);
    }
    translate([pocket_left,cut_y-1,pocket_bottom])
        cube([pocket_width,chamber_near_y+0.1-(cut_y-1),pocket_height]);
}
