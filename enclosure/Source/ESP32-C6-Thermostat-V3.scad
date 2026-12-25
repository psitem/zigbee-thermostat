// ESP32-C6 Zigbee thermostat enclosure   |   V3
// All dimensions are millimetres. Render with F6 before exporting an STL.
// Both print parts stand on the bed. Assembly is a reference view only.
// Origin at the USB end of the PCB. Positive X leads toward the antenna.
// The mounting lug is on the low-Y side in the assembled view.

/* [Output] */
part = "layout"; // [layout,base,lid,assembly,exploded]
// Select the USB socket(s) to leave accessible. 'near' means nearest the screw.
access = "both"; // [both,near,far]
// Optional compact footprint with the cable tie shelf removed
cable_shelf = true;

/* [Lid] */
membrane = 0.20;
window_d = 4.6;
led_position = [25.0,14.1];
// Positive draw gently pulls the lid down. Use zero to relax the clips.
draw = 0.12; // [0:0.01:0.17]
mark_usb = true;

/* [Board dimensions] */
pcb_thickness = 1.6;
pcb_total_height = 4.8;
pcb_width = 28.2;
antenna_end = 52.4;
usb_protrusion = 0.7;
// These three dimensions come from the working fit and the board photo.
pcb_length = 46.0;
shoulder_clearance = 0.12;
usb_center_y = [6.25,21.7];

/* [Mount] */
screw_x = 32;
screw_y = -9.6;
screw_shank_d = 5.0;
screw_head_d = 10.0;

/* [Hidden] */
$fn=64;
eps=0.02;
e=eps;
floor_t=1.8;
under_pcb_gap=3.0;
pcb_z=floor_t+under_pcb_gap;
pcb_top=pcb_z+pcb_thickness;
base_h=13.0;
plate=1.6;
panel_add=0.8;
rib_height=2.2;
rib_wall=1.3;
body_w=pcb_width;
mid=body_w/2;
inside_y0=-0.22;
inside_y1=pcb_width-inside_y0;
inside_x0=-usb_protrusion-0.25;
inside_x1=antenna_end+0.25;
wall=2.4;
outer_x0=inside_x0-wall;
outer_x1=inside_x1+wall;
outer_y0=inside_y0-wall;
outer_y1=inside_y1+wall;
ox0=outer_x0; ox1=outer_x1; oy0=outer_y0; oy1=outer_y1;
ix1=inside_x1; iy0=inside_y0;
corner_radius=2.4;
edge_chamfer=0.4;
pcb_hold_clearance=0.12;
pcb_clip_x=[10,42];
pcb_clip_width=6.0;
pcb_clip_tip=0.42;
pcb_clip_face=0.17;
pcb_clip_back=-0.65;
pcb_fixed_face=-0.14;
pcb_clip_top=1.3;
ear_t=4.4;
ear_r=7.6;
apron_len=10;
tie_x=ox0-apron_len/2;
apron_t=3.4;
bay_y0=-0.52;
bay_y1=pcb_width-bay_y0;
bay_ch=0.60;
cap_lip=0.60;
pocket_x=[18,32];
pocket_width=7.06;
pocket_top=4.0;
pocket_bottom=6.0;
pocket_depth=0.68;
arm_width=6.4;
arm_thickness=0.90;
arm_space=0.15;
tooth=0.60;
ramp=0.80;
root_r=0.55;
peak_flat=0.32;
reach=5.8;
guide_gap=0.12;
slope=tooth/ramp;
start=pocket_top-draw-arm_space/slope;
peak=start+ramp;
key_left=4.6;
key_right=11.1;

assert(part=="layout" || part=="base" || part=="lid" || part=="assembly" || part=="exploded");
assert(access=="both" || access=="near" || access=="far");
assert(window_d>0 && window_d<7.5 && membrane>0 && membrane<plate);
assert(screw_head_d>screw_shank_d && screw_head_d<2*(ear_r-1.4));
assert(draw>=0 && draw<=0.17 && arm_width<pocket_width);
assert(arm_space<tooth && tooth-arm_space<pocket_depth);
assert(reach<pocket_bottom && reach-peak-peak_flat>=tooth);
assert(base_h-rib_height>pcb_z+pcb_total_height);
assert(base_h-reach>pcb_top && base_h-cap_lip>pcb_z+pcb_total_height);

module rrect(x0,x1,y0,y1,r,z,h) {
    assert(x1-x0>2*r && y1-y0>2*r);
    translate([0,0,z]) linear_extrude(height=h)
        hull() for(x=[x0+r,x1-r],y=[y0+r,y1-r])
            translate([x,y]) circle(r=r);
}
module cuboid(x0,x1,y0,y1,z0,z1) {
    translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);
}
module opposite_side() {
    translate([0,pcb_width,0]) mirror([0,1,0]) children();
}
module yz_prism(x0,w,points) {
    translate([x0,0,0]) rotate([90,0,90])
        linear_extrude(height=w) polygon(points);
}
module xz_prism(y0,w,points) {
    translate([0,y0+w,0]) rotate([90,0,0])
        linear_extrude(height=w) polygon(points);
}

module both_sides() {
    children();
    translate([0,body_w,0]) mirror([0,1,0]) children();
}

module mounting_lug() {
    // The two tapered ribs spread the load into the sidewall.
    difference() {
        union() {
            hull() {
                translate([screw_x,screw_y,0]) cylinder(r=ear_r,h=ear_t);
                for(s=[-1,1])
                    translate([screw_x+s*8.3,oy0-0.75,0])
                        cylinder(r=2.4,h=ear_t);
            }
            for (s=[-1,1]) yz_prism(screw_x+s*8.1-1.05,2.1,[
                [oy0-3.9,ear_t-0.3],[oy0+0.28,ear_t-0.3],
                [oy0+0.28,ear_t+3.6],[oy0-0.5,ear_t+3.6],
                [oy0-3.9,ear_t+0.2]
            ]);
        }
        translate([screw_x,screw_y,-eps]) cylinder(d=screw_shank_d,h=ear_t+2*eps);
        depth=(screw_head_d-screw_shank_d)/2;
        translate([screw_x,screw_y,ear_t-depth])
            cylinder(h=depth+eps,d1=screw_shank_d,d2=screw_head_d+2*eps);
        // Recessed radial grooves leave the remaining lands flush to the wall.
        for (a=[0:30:330]) translate([screw_x,screw_y,0]) rotate([0,0,a])
            yz_prism(3.6,3.45,[[-0.74,-eps],[0.74,-eps],[0.32,0.4],[-0.32,0.4]]);
    }
}

module cable_tie_cuts() {
    // Thread up through the central slot and around either outside notch.
    // A shallow transverse recess keeps the return run against the wall flat.
    rrect(tie_x-2.15,tie_x+2.15,mid-1.12,mid+1.12,0.70,-eps,apron_t+2*eps);
    for (y=[oy0,oy1]) rrect(tie_x-2.15,tie_x+2.15,y-1.1,y+1.1,
                             0.66,-eps,apron_t+2*eps);
    xz_prism(oy0-0.1,oy1-oy0+0.2,[
        [tie_x-2.32,-eps],[tie_x+2.32,-eps],
        [tie_x+2.32,0.96],[tie_x+1.68,1.60],
        [tie_x-1.68,1.60],[tie_x-2.32,0.96]
    ]);
}
module pocket(x) {
    cuboid(x-pocket_width/2,x+pocket_width/2,iy0-pocket_depth,
           iy0+0.1,base_h-pocket_bottom,base_h-pocket_top);
    // Entry relief at the rim clears the curved outer catch root.
    yz_prism(x-pocket_width/2,pocket_width,[
        [iy0+0.08,base_h-0.84],[iy0+0.08,base_h+eps],
        [iy0-0.78,base_h+eps]
    ]);
}
module key_cut() {
    // Captured keys replace the longitudinal index formerly at the port end.
    cuboid(key_left,key_right,iy0-0.74,iy0+0.10,base_h-1.60,base_h+eps);
}
module common_bay() {
    // One unobstructed span, open to the rim. Its roof is printed on the lid.
    yz_prism(ox0-0.2,0.45-ox0+0.2,[
        [bay_y0,base_h+eps],[bay_y0,apron_t+bay_ch],
        [bay_y0+bay_ch,apron_t],[bay_y1-bay_ch,apron_t],
        [bay_y1,apron_t+bay_ch],[bay_y1,base_h+eps]
    ]);
}
module body() {
    difference() {
        union() {
            rrect(ox0,ox1,oy0,oy1,corner_radius,0,base_h);
            if (cable_shelf)
                rrect(ox0-apron_len,ox1,oy0,oy1,corner_radius,0,apron_t);
            mounting_lug();
        }
        rrect(inside_x0,inside_x1,inside_y0,inside_y1,0.8,floor_t,base_h-floor_t+eps);
        common_bay();
        if (cable_shelf) cable_tie_cuts();
        both_sides() {
            for (xc=pocket_x) pocket(xc);
            key_cut();
        }
        for (xc=pcb_clip_x) pcb_flex_relief(xc);
        // Shallow release scoop. A narrow inner rim still backs the joint.
        translate([42.6,oy1+0.1,base_h+5.0]) rotate([90,0,0])
            cylinder(r=6.5,h=1.90,$fn=96);
    }
}

module pcb_flex_relief(xc) {
    // Pocket behind the PCB spring arm provides room to flex outwards.
    // The outer wall is never penetrated, and the root is bonded to the floor.
    // 45-degree roof avoids an unsupported recess ceiling.
    translate([0,0,floor_t]) yz_prism(xc-pcb_clip_width/2-0.50,pcb_clip_width+1.0,[
        [-1.64,0], [inside_y0+0.18,0],
        [inside_y0+0.18,pcb_top-floor_t+pcb_clip_top+0.2+(inside_y0+0.18+1.64)],
        [-1.64,pcb_top-floor_t+pcb_clip_top+0.2]
    ]);
}

module pcb_flexible_clip(xc) {
    // Full-height spring arm: preload on bare PCB edge, catch above edge.
    // The ramp permits insertion; the short ledge holds the board down.
    yz_prism(xc-pcb_clip_width/2,pcb_clip_width,[
        [pcb_clip_back,floor_t-eps],
        [pcb_clip_face,floor_t-eps],
        [pcb_clip_face,pcb_top+0.06],
        [pcb_clip_tip,pcb_top+pcb_hold_clearance],
        [pcb_clip_tip,pcb_top+0.40],
        [pcb_clip_face,pcb_top+pcb_clip_top],
        [pcb_clip_back,pcb_top+pcb_clip_top]
    ]);
}
module pcb_fixed_clip(xc) {
    // Rigid ledges on the opposite side. Insert that edge first.
    yz_prism(xc-pcb_clip_width/2,pcb_clip_width,[
        [inside_y0-0.40,pcb_z-0.9],
        [pcb_fixed_face,pcb_z-0.9],
        [pcb_fixed_face,pcb_top+0.06],
        [pcb_clip_tip,pcb_top+pcb_hold_clearance],
        [pcb_clip_tip,pcb_top+0.40],
        [pcb_fixed_face,pcb_top+pcb_clip_top],
        [inside_y0-0.40,pcb_top+pcb_clip_top]
    ]);
}
module rear_shoulder_spring() {
    // These two small bumpers contact the main substrate shoulders rather
    // than the antenna. Their tops are ramped to tolerate imperfect knowledge
    // of the exact substrate length and to admit the PCB during insertion.
    front = pcb_length + shoulder_clearance;
    xz_prism(0.55,2.2,[
        [front+0.55,floor_t-eps],
        [front+1.35,floor_t-eps],
        [front+1.35,pcb_top+0.70],
        [front+0.55,pcb_top+0.70],
        [front,pcb_top+0.23],
        [front,pcb_top-0.25],
        [front+0.55,pcb_top-0.85]
    ]);
}
module pcb_supports() {
    // Raised supports are beneath the unpopulated rectangular PCB only.
    for (xc=[5,22,40])
        cuboid(xc-1.1,xc+1.1,1.2,pcb_width-1.2,floor_t-eps,pcb_z);
    // Narrow fixed reference surfaces, with a modest clearance on the spring side.
    for (xc=[4,26,pcb_length-0.7]) {
        cuboid(xc-0.7,xc+0.7,inside_y0-0.10,-0.12,floor_t-eps,pcb_top+0.05);
        opposite_side()
            cuboid(xc-0.7,xc+0.7,inside_y0-0.10,-0.14,floor_t-eps,pcb_top+0.05);
    }

    // An internal shelf backs the USB-side PCB edge from below. The solid
    // nose stops the substrate 0.6 mm below its top surface, below both sockets.
    // There is no post extending to the lid or above the USB sockets.
    cuboid(-0.42,2.05,0.5,pcb_width-0.5,floor_t-eps,pcb_z);
    xz_prism(13.10,1.84,[
         [-1.54,floor_t-eps],[1.9,floor_t-eps],[1.9,pcb_z],
         [-0.10,pcb_z],[-0.10,pcb_top-0.60],[-1.15,pcb_top-0.60],
         [-1.54,pcb_z-0.15]
    ]);

    // Compliant shoulder bumpers limit longitudinal play without clamping
    // or intentionally preloading the antenna.
    rear_shoulder_spring();
    opposite_side() rear_shoulder_spring();
    for (xc=pcb_clip_x) {
        pcb_flexible_clip(xc);
        opposite_side() pcb_fixed_clip(xc);
    }
}
module base() {
    union() { body(); pcb_supports(); }
}

module rounded(x0,x1,y0,y1,r,h) {
    hull() for(x=[x0+r,x1-r],y=[y0+r,y1-r])
        translate([x,y,0]) cylinder(h=h,r=r);
}

module face() {
    // A full flat bearing surface spans the rim. Only the outer face is beveled.
    hull() for(x=[ox0+corner_radius,ox1-corner_radius],
               y=[oy0+corner_radius,oy1-corner_radius]) {
        translate([x,y,0])
            cylinder(h=edge_chamfer,r1=corner_radius-edge_chamfer,r2=corner_radius);
        translate([x,y,edge_chamfer-e])
            cylinder(h=plate-edge_chamfer+e,r=corner_radius);
    }
}
module window_recess() {
    // Keep the closed LED membrane flat on the build plate.
    translate([led_position[0],led_position[1],membrane])
        cylinder(h=plate-membrane+e,d=window_d,$fn=64);
}
module brace() {
    // A continuous rectangular rib connects all four corners of the inner panel.
    // A wide circular relief keeps reinforcement away from the window.
    x0=1.6; x1=50.6; y0=2.50; y1=body_w-y0; r=3.6;
    translate([0,0,plate-e]) difference() {
        rounded(x0,x1,y0,y1,r,rib_height+e);
        translate([0,0,panel_add+e])
            rounded(x0+rib_wall,x1-rib_wall,y0+rib_wall,y1-rib_wall,
                    r-rib_wall,rib_height-panel_add+e);
        translate([led_position[0],led_position[1],-e])
            cylinder(h=panel_add+3*e,r1=4.5-2*e,r2=4.5+panel_add+e);
    }
}

module catch(xpos) {
    // Both root transitions are quarter circles, tangent to the panel and arm.
    y=iy0+arm_space;
    b=y+arm_thickness;
    r=root_r;
    translate([0,0,plate]) yz_prism(xpos-arm_width/2,arm_width,concat(
        [[y-r,-eps],[b+r,-eps]],
        [for(a=[270:-10:180]) [b+r+r*cos(a),r+r*sin(a)]],
        [[b,reach],[y,reach],[y-tooth,peak+peak_flat],[y-tooth,peak],[y,start]],
        [for(a=[0:-10:-90]) [y-r+r*cos(a),r+r*sin(a)]]
    ));
}
module guide(length,h=1.8,t=1.0) {
    yz_prism(0,length,[[0,-eps],[t,-eps],[t,h],[0.34,h],[0,h-0.34]]);
}
module lid_guides() {
    translate([0,0,plate]) {
        both_sides() {
            translate([3.1,iy0+guide_gap,0]) guide(9.2);
            translate([39.0,iy0+guide_gap,0]) guide(9.6);
            translate([key_left+0.18,iy0-0.53,0])
                guide(key_right-key_left-0.36,1.32,0.95);
        }
        translate([ix1-guide_gap,4.1,0]) rotate([0,0,90]) guide(body_w-8.2);
    }
}
module port_roof() {
    // Printed in one piece with the lid, avoiding a bridge across the bay.
    low=bay_y0+0.34; high=bay_y1-0.34;
    cuboid(ox0,inside_x0-0.12,low,high,plate-eps,plate+cap_lip);
    // In print coordinates the mounting lug will be on the high-Y side.
    // Each optional lid covers one half of the bay with a broad solid wall.
    if (access!="both") {
        left=(access=="near") ? low+0.05 : mid+0.12;
        right=(access=="near") ? mid-0.12 : high-0.05;
        d=plate+base_h-apron_t-0.35;
        yz_prism(ox0,1.56,[
            [left,plate+0.30],[right,plate+0.30],
            [right,d-0.62],[right-0.62,d],
            [left+0.62,d],[left,d-0.62]
        ]);
    }
}

module usb_mark() {
    // Raised inside only. Viewed from the clip side the arrow points to USB.
    translate([0,0,plate+panel_add-e]) linear_extrude(height=0.4+e,convexity=5) {
        polygon([[3.9,mid],[5.9,mid-1.7],[5.9,mid+1.7]]);
        translate([6.85,mid]) text("USB",size=3.05,
            font="Liberation Sans:style=Bold",halign="left",valign="center",$fn=28);
    }
}

module lid() {
    difference() {
        union() {
            face();
            brace();
            lid_guides();
            port_roof();
            both_sides() for (x=pocket_x) catch(x);
            if(mark_usb) usb_mark();
        }
        window_recess();
    }
}
module board_reference() {
    color("#36423b") cuboid(0,pcb_length,0,pcb_width,pcb_z,pcb_top);
    color("#777c80") cuboid(27.0,45.9,4.7,pcb_width-4.7,pcb_top,pcb_z+pcb_total_height);
    color("#2e3032") cuboid(45.9,antenna_end,4.7,pcb_width-4.7,pcb_top,pcb_top+0.9);
    for (y=usb_center_y) color("#b4b9bd")
        cuboid(-usb_protrusion,6.5,y-4.55,y+4.55,pcb_top,pcb_z+pcb_total_height);
    color("white") translate([led_position[0]-1.5,led_position[1]-1.5,pcb_top])
        cube([3.0,3.0,1.5]);
}
module seated_lid(lift=0) {
    translate([0,body_w,base_h+plate+lift]) rotate([180,0,0]) lid();
}
if(part=="base") base();
else if(part=="lid") lid();
else if(part=="layout") {
    color("#373d43") base();
    color("#f1dfba") translate([0,oy1-oy0+10,0]) lid();
}
else {
    color("#373d43") base();
    %board_reference();
    color("#f1dfba") seated_lid(part=="exploded" ? 20 : 0);
}
