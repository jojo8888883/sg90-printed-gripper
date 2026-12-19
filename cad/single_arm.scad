// SG90 单摆臂夹爪 · 独立概念设计
// 全部打印几何在本文件内创建。单位 mm，实物试装待验证。

/* [显示与导出] */
part = "assembly"; // [assembly:装配,base:固定侧和舵机座,moving_jaw:活动夹指]
open_angle = 18.3; // [0:0.1:29]

/* [SG90 接口，试配前按实物调整] */
// 机身名义长和宽取 TowerPro SG90 Analog 数据。包络与紧固件为示意。
servo_window = [23.8, 13.0];
servo_center_x = -6.3;
servo_mount_pitch = 27.5;
servo_mount_d = 2.2;
horn_bolt_pitch = 15.0;
horn_slot_width = 2.2;
horn_slot_travel = 1.4;
centre_access_d = 6.4;
jaw_z = 12.4;

/* [夹爪几何] */
plate_h = 3.6;
jaw_thickness = 4.2;
pad_start_x = 31;
pad_end_x = 44;
fixed_face_y = 10.8;
moving_face_y = 9;

$fn = 48;
epsilon = 0.04;

module round_rect(size, r) {
    offset(r = r) square([size[0] - 2*r, size[1] - 2*r], center = true);
}

module base() {
    difference() {
        union() {
            linear_extrude(plate_h)
                translate([-9.5, 4.25]) round_rect([43, 37.5], 2.2);
            linear_extrude(jaw_z + jaw_thickness + 0.4)
                polygon([
                    [3,14], [14,13.2], [24,12.0],
                    [pad_start_x,fixed_face_y], [pad_end_x,fixed_face_y],
                    [45.5,12.3], [45.5,16.0], [43.8,17.4],
                    [30,17.4], [23,19.0], [12,22.5], [2,22.5]
                ]);
        }
        translate([servo_center_x, 0, plate_h/2])
            cube([servo_window[0], servo_window[1], plate_h+2*epsilon], center = true);
        for (x = [servo_center_x - servo_mount_pitch/2, servo_center_x + servo_mount_pitch/2])
            translate([x,0,-epsilon])
                cylinder(h = plate_h + 2*epsilon, d = servo_mount_d);
        for (y = [-10, 15])
            translate([-26,y,-epsilon])
                cylinder(h = plate_h + 2*epsilon, d = 3.2);
    }
}

module screw_slot(x) {
    hull() {
        for (dx = [-horn_slot_travel/2, horn_slot_travel/2])
            translate([x+dx,0]) circle(d = horn_slot_width);
    }
}

module moving_jaw() {
    linear_extrude(jaw_thickness)
        difference() {
            union() {
                circle(r = 10.8);
                polygon([
                    [-1,-7.5], [10,-8.0], [21,-4.0], [29,1.6],
                    [41.8,2.8], [pad_end_x,4.2], [pad_end_x,moving_face_y],
                    [pad_start_x,moving_face_y], [18,7.2], [9,7.2], [-1,7.5]
                ]);
            }
            circle(d = centre_access_d);
            for (x = [-horn_bolt_pitch/2, horn_bolt_pitch/2])
                screw_slot(x);
        }
}

// 从上方装入舵机。打印件的平面孔为装配预留值。
module servo_reference() {
    union() {
        translate([servo_center_x,0,-16.6])
            linear_extrude(24.0) round_rect([23,12.2], 0.65);
        translate([servo_center_x,0,plate_h])
            linear_extrude(1.65)
                difference() {
                    round_rect([32.3,12.2], 1.5);
                    for (x = [-servo_mount_pitch/2, servo_mount_pitch/2])
                        translate([x,0]) circle(d = servo_mount_d);
                }
        translate([0,0,7.4-epsilon]) cylinder(h = 2.5+epsilon, r = 4.7);
        translate([0,0,9.7]) cylinder(h = 2.2, r = 2.35);
    }
}

// 原配双臂舵盘的简化包络。通过两颗螺钉与摆臂搭接。
module horn_reference() {
    translate([0,0,jaw_z-1.95])
        linear_extrude(1.90)
            difference() {
                union() {
                    round_rect([22.2,5.5], 2.5);
                    circle(r = 4.5);
                }
                circle(d = 2.5);
                for (x = [-horn_bolt_pitch/2, horn_bolt_pitch/2])
                    translate([x,0]) circle(d = 1.9);
            }
}

if (part == "base") base();
if (part == "moving_jaw") moving_jaw();
if (part == "assembly") {
    color("#c4d2e2") base();
    color("#427cc7") servo_reference();
    rotate([0,0,-open_angle]) {
        color("#e8dcc0") horn_reference();
        translate([0,0,jaw_z]) color("#e9a254") moving_jaw();
    }
}
