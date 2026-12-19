// SG90 夹爪短接头 V1 · 单位 mm
// 默认显示 A 档接头。导出单件时选择 model，按 F6，再导出 STL。
// 装配与夹指视图需要 upstream/Finger.STL。

/* [零件 / View] */
model = "hub_A"; // [assembly, hub_A, hub_B, fit_seat, driven_finger]
assembly_hub = "A"; // [A,B]
exploded_distance = 7; // [0:0.5:15]

/* [SG90 花键 / Servo spline] */
shaft_A = 4.70;        // A 档参考轴齿顶直径
shaft_B = 4.90;        // B 档参考轴齿顶直径
radial_fit = 0.08;     // 孔轮廓在半径方向的设计余量
tooth_count = 21;
tooth_depth = 0.25;    // 近似花键径向齿高
socket_depth = 3.20;   // 总孔深，含入口倒角
cap = 1.20;            // 中心螺钉承压面厚度
servo_screw_hole = 2.50;

/* [夹指接口 / Finger interface] */
pilot_diameter = 8.00;
pilot_diametral_clearance = 0.40;
ear_width = 4.65;      // 原夹指横槽宽约 5.00
ear_thickness = 1.80;  // 原夹指槽深约 2.00
ear_pitch = 7.20;      // 从舵机轴线到侧面 M2 螺钉的距离
locking_hole = 2.30;
countersink_diameter = 4.40;  // 90° 沉头，开在舵机侧

/* [Hidden] */
$fn = 96;
eps = 0.03;
root = [16.81451, 52.65504]; // 从原 STL 的圆孔和横槽定位
slot_floor = 2.00;
plate_back = 4.00;
finger_side_x = 31.8000011444; // 原夹指面积最大的平侧面，用来贴床
hub_height = cap + socket_depth;
mouth_height = 0.32;
mouth_relief = 0.10;
tip_bevel = 0.20;
seat_diameter = pilot_diameter + pilot_diametral_clearance;
countersink_depth = (countersink_diameter - locking_hole) / 2;

// 独立构造的试配齿形。一个节距的两侧分别是凹谷、斜面与齿顶。
// 圆周不重复端点。minor 和 major 都已加入 radial_fit。
function spline_stations(shaft) =
    let(major = shaft/2 + radial_fit, minor = major - tooth_depth,
        stations = [[-0.50, minor], [-0.43, minor], [-0.16, major],
                    [0, major], [0.16, major], [0.43, minor]])
    [for (i = [0:tooth_count-1], s = stations)
        [(i+s[0])*360/tooth_count, s[1]]];

module socket_tool(shaft) {
    stations = spline_stations(shaft);
    n = len(stations);
    opening_radius = (shaft/2 + radial_fit) + mouth_relief;
    // 用同一组圆周节点逐层放样。两个下环构成直齿段，上环逐渐退齿。
    rings = [[cap,0], [hub_height-mouth_height,0], [hub_height+eps,1+eps/mouth_height]];
    points = [for (ring = rings, s = stations)
        let(r = s[1] + (opening_radius-s[1])*ring[1])
        [r*cos(s[0]), r*sin(s[0]), ring[0]]];
    faces = concat(
        [[for (i=[0:n-1]) i]],
        [for (k=[0:1], i=[0:n-1]) each
            let(a=k*n+i, b=k*n+(i+1)%n) [[a,a+n,b+n], [a,b+n,b]]],
        [[for (i=[n-1:-1:0]) 2*n+i]]);
    polyhedron(points,faces,convexity=8);
}

module hub_blank(is_B) {
    union() {
        rotate_extrude()
            polygon([[0,0], [pilot_diameter/2,0],
                     [pilot_diameter/2,hub_height-tip_bevel],
                     [pilot_diameter/2-tip_bevel,hub_height], [0,hub_height]]);
        difference() {
            hull()
                for (side = [-1,1])
                    translate([ear_pitch*side,0,0]) cylinder(d=ear_width, h=ear_thickness);
            // B 档在实心短耳末端留平边，方便打印后识别。
            if (is_B)
                translate([ear_pitch+ear_width/2-0.75,-ear_width,-eps])
                    cube([ear_width,2*ear_width,ear_thickness+2*eps]);
        }
    }
}

module hub(is_B=false) {
    shaft = is_B ? shaft_B : shaft_A;
    outer_socket = shaft + 2*radial_fit;
    assert(pilot_diameter > outer_socket + 2*mouth_relief);
    assert(socket_depth > mouth_height && ear_thickness <= slot_floor);
    difference() {
        hub_blank(is_B);
        translate([0,0,-eps]) cylinder(d=servo_screw_hole,h=hub_height+2*eps);
        socket_tool(shaft);
        translate([-ear_pitch,0,-eps]) cylinder(d=locking_hole, h=ear_thickness+2*eps);
    }
}

// 坐标原点在原夹指根部轴线上，Z=0 是十字槽开口面。
module finger_local() {
    difference() {
        translate([-root[0],-root[1],0]) import("upstream/Finger.STL",convexity=12);
        translate([0,0,-eps]) cylinder(d=seat_diameter,h=plate_back+2*eps);
        translate([-ear_pitch,0,-eps]) cylinder(d=locking_hole,h=plate_back+2*eps);
        // M2 沉头从舵机侧装入，螺母留在短耳侧。
        translate([-ear_pitch,0,plate_back-countersink_depth])
            cylinder(d1=locking_hole,d2=countersink_diameter+2*eps,h=countersink_depth+eps);
    }
}

module fit_seat() {
    // 直接截取主动夹指的真实根部，翻面让十字槽朝上试装。
    translate([0,0,plate_back]) rotate([180,0,0])
        intersection() {
            finger_local();
            translate([-10.5,-5.5,0]) cube([21,11,plate_back]);
        }
}

module finger_print_orientation() {
    translate([0,0,finger_side_x-root[0]]) rotate([0,90,0]) finger_local();
}

if (model == "hub_A") hub(false);
else if (model == "hub_B") hub(true);
else if (model == "fit_seat") fit_seat();
else if (model == "driven_finger") finger_print_orientation();
else if (model == "assembly") {
    color([0.86,0.85,0.80]) finger_local();
    color([0.15,0.60,0.66]) translate([0,0,slot_floor-ear_thickness-exploded_distance])
        hub(assembly_hub == "B");
}
