// SG90 夹爪 V2 · 毫米。固定侧需 upstream/GripperArm.STL，活动侧需另外从 hub.scad 导出 driven_finger。
// 预览中的 0° 是设计平面相抵的位置。打印时选一个零件，F6 后导出 STL。

/* [视图和导出] */
part = "tip_sample"; // [assembly, fixed_body, moving_jaw, tip_sample]
opening_angle = 12; // [0:0.5:18]

/* [夹持端] */
pad_width = 9.0;       // 横跨工件的夹头总宽
groove_radius = 3.0;   // 浅圆槽的截面半径
groove_depth = 1.5;    // 每个夹面单侧后退的深度
groove_center = 8.25;  // 槽中心距最前端的纵向距离
edge_bevel = 0.45;     // 夹面两侧倒角

/* [Hidden] */
nose_lead = 0.80;
nose_setback = 0.65;
pad_end = 12.00;
splice = 18.00;
bridge = 16.55;
arc_steps = 32;
frame_origin = [25.8423519135, 97.6486434937, 8.0];
servo_to_nose = 102.9836807251 - 52.65504;
moving_print_side = 31.8000011444 - 16.81451;
moving_mid_z = 21.0;

// 共同坐标系中夹面位于 X=0，Y=0 为爪尖，负 Y 通向舵机。
// 两件各自在这个坐标系中建模，只有装配预览会翻转活动侧。
module reference(moving) {
    if (moving)
        translate([moving_print_side,-servo_to_nose,-moving_mid_z])
            rotate([0,-90,0]) import("upstream/DrivenFinger_V1.stl",convexity=12);
    else
        translate(-frame_origin) import("upstream/GripperArm.STL",convexity=12);
}

function mix(a,b,t) = a+(b-a)*t;
function outer_wall(d) = mix(3.30,6.00,(d-nose_lead)/(pad_end-nose_lead));

// 每个截面记录距前端的距离、内表面、背面、宽度。圆槽轴向为 Z。
function face_sections() =
    let(span = acos(1-groove_depth/groove_radius))
    concat([[0,nose_setback,2.65,pad_width-1.4], [nose_lead,0,3.30,pad_width]],
        [for(i=[0:arc_steps])
            let(a=-span+2*span*i/arc_steps,
                d=groove_center+groove_radius*sin(a),
                u=(i==0 || i==arc_steps) ? 0 : groove_radius*cos(a)-(groove_radius-groove_depth))
            [d,u,outer_wall(d),pad_width]],
        [[pad_end,0,6,pad_width]]);

// 两根原夹臂背部偏置不同。缓缓过渡到各自的原始截面。
function blend_section(d,moving) =
    let(t=(d-pad_end)/(splice-pad_end), s=t*t*(3-2*t),
        inner=moving ? 8.533 : 3.112, outer=moving ? 12.856 : 7.030)
    [d, mix(0,inner,s), mix(6,outer,s), mix(pad_width,13.00,s)];

function ring(s) =
    let(d=s[0], a=s[1], b=s[2], w=s[3]/2, e=edge_bevel)
    [[a+e,-d,-w],[b-e,-d,-w],[b,-d,-w+e],[b,-d,w-e],
     [b-e,-d,w],[a+e,-d,w],[a,-d,w-e],[a,-d,-w+e]];

module loft(sections) {
    last=len(sections)-1;
    points=[for(s=sections) each ring(s)];
    faces=concat([[for(i=[0:7]) i]],
        [for(k=[0:last-1],i=[0:7]) each
            let(a=k*8+i,b=k*8+(i+1)%8) [[a,a+8,b+8],[a,b+8,b]]],
        [[for(i=[7:-1:0]) last*8+i]]);
    polyhedron(points,faces,convexity=12);
}

module span(d0,d1) {
    translate([-100,-d1,-90]) cube([200,d1-d0,180]);
}

module revised(moving) {
    union() {
        intersection() { reference(moving); span(splice,160); }
        loft(concat(face_sections(),[for(d=[13,14,15,16,bridge]) blend_section(d,moving)]));
        // 将衔接段压入夹臂 0.20 mm，截面稍收窄，避免共面拼接。
        hull() {
            loft([blend_section(16,moving),blend_section(bridge,moving)]);
            center = [moving ? 10.69 : 5.07, 0, 0];
            translate(center) scale([0.985,1,0.985]) translate(-center)
                intersection() { reference(moving); span(splice+0.1,splice+0.2); }
        }
    }
}

module moving_in_assembly() {
    translate([0,-servo_to_nose,0]) rotate([0,0,opening_angle])
        translate([0,servo_to_nose,0]) rotate([0,180,0]) revised(true);
}

groove_halfwidth = sqrt(2*groove_radius*groove_depth-pow(groove_depth,2));
assert(groove_radius>0 && groove_depth>0 && groove_depth<=groove_radius);
assert(groove_center-groove_halfwidth>nose_lead && groove_center+groove_halfwidth<pad_end);
assert(pad_width>1.4+2*edge_bevel && edge_bevel>0 && 2*edge_bevel<2.65-nose_setback);
assert(outer_wall(groove_center-groove_halfwidth)>groove_depth+2*edge_bevel);

if (part=="fixed_body") translate(frame_origin) revised(false);
else if (part=="moving_jaw")
    rotate([0,90,0]) translate([-moving_print_side,servo_to_nose,moving_mid_z]) revised(true);
else if (part=="tip_sample") translate([0,0,pad_width/2]) loft(face_sections());
else if (part=="assembly") {
    color([0.83,0.83,0.78]) revised(false);
    color([0.30,0.72,0.67]) moving_in_assembly();
}
