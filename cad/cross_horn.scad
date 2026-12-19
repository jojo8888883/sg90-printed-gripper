// SG90 原配十字舵盘与原版主动夹指。单位 mm。
// 用 OpenSCAD 打开，选零件，按 F6 后导出 STL。
/* [导出] */
part = "active_jaw"; // [active_jaw:主动夹指,fit_coupon:横槽试配小样]

/* [嵌合尺寸] */
slot_width = 6.20;      // 两只短臂贴合区的净宽
slot_depth = 2.10;      // 从舵盘插入面的槽深
pilot_diameter = 8.10; // 舵盘中心圆柱穿过夹指的孔径
long_arm_relief = 7.20; // 上下两长臂经过的让位口宽
center_relief = 9.40;  // 浅槽交汇处让开舵盘根部圆角
lead_chamfer = 0.25;

/* [Hidden] */
source = "upstream/Finger.STL";
source_axis = [16.81451, 52.65504, 0];
plate_thickness = 4.00;
mouth_depth = 0.40;
eps = 0.05;
$fn = 96;

assert(slot_depth > mouth_depth && slot_depth <= plate_thickness - 1.50);
assert(slot_width > 0 && pilot_diameter > 0 && pilot_diameter < center_relief);

module channel(span, width) {
    top_width = width + 2 * lead_chamfer;
    translate([0, 0, -eps])
        linear_extrude(height=mouth_depth + eps, scale=[1, width/top_width])
            square([span, top_width], center=true);
    translate([0, 0, mouth_depth - 0.02])
        linear_extrude(height=slot_depth - mouth_depth + 0.02)
            square([span, width], center=true);
}

module edited_finger() {
    difference() {
        translate(-source_axis) import(source, convexity=12);
        channel(32, slot_width);
        rotate([0,0,90]) channel(24, long_arm_relief);
        translate([0,0,-eps]) cylinder(d=center_relief, h=slot_depth + eps);
        translate([0,0,-eps]) cylinder(d=pilot_diameter, h=plate_thickness + 2*eps);
        translate([0,0,plate_thickness-mouth_depth])
            cylinder(d1=pilot_diameter, d2=pilot_diameter + 2*lead_chamfer, h=mouth_depth + eps);
    }
}

if (part == "active_jaw") {
    // 大平侧面贴床，沿用原版夹指的打印方向。
    translate([0, 7.311893, 31.8000011444 - source_axis[0]])
        rotate([0,90,0]) edited_finger();
}

if (part == "fit_coupon") {
    // 截取真实连接板，槽口向上，便于快速试配。
    translate([0,0,plate_thickness]) rotate([180,0,0])
        intersection() {
            edited_finger();
            translate([-16,-12,-eps]) cube([32,24,plate_thickness+eps]);
        }
}
