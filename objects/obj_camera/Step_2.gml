/// obj_camera End Step —— 比率デッドゾーン／整数スナップ／パララックス

// 追従先の確定
if (!instance_exists(target)) {
    var inst = instance_find(target_object, 0);
    if (inst != noone) target = inst; else exit;
}

var cam = view_camera[0];
var cx  = camera_get_view_x(cam);
var cy  = camera_get_view_y(cam);
var cw  = camera_get_view_width(cam);
var ch  = camera_get_view_height(cam);

var px = target.x;
var py = target.y;

// 見越し量（プレイヤーの実移動量 hsp があれば採用）
var la = 0;
if (look_ahead != 0) {
    var vel = 0;
    if (variable_instance_exists(target, "hsp")) vel = target.hsp;
    la = look_ahead * sign(vel);
}

// ===== デッドゾーン境界（“帯の大きさ”から求める：直感的仕様）=====
var zw = clamp(cw * zone_w_ratio, 0, cw);   // 横帯の幅
var zh = clamp(ch * zone_h_ratio, 0, ch);   // 縦帯の高さ

var left   = cx + floor((cw - zw) * 0.5);
var right  = cx + cw - floor((cw - zw) * 0.5);
var top    = cy + floor((ch - zh) * 0.5);
var bottom = cy + ch - floor((ch - zh) * 0.5);

// 目標カメラ位置
var nx = cx;
var ny = cy;

// 横方向
var focus_x = px + la;

if (!lock_to_screen) {
    if (focus_x < left)        nx = focus_x - (left - cx);
    else if (focus_x > right)  nx = focus_x - (right - cx);
} else {
    // 画面切替式：1画面幅でスナップ
    var seg = cw; // =384
    nx = floor(px / seg) * seg;
}

// 縦方向
if (follow_y) {
    if (py < top)         ny = py - (top - cy);
    else if (py > bottom) ny = py - (bottom - cy);
}

// ルーム境界にクランプ
nx = clamp(nx, 0, max(0, room_width  - cw));
ny = clamp(ny, 0, max(0, room_height - ch));

// スムージング（1.0なら即）
if (smooth_fac < 1) {
    nx = lerp(cx, nx, smooth_fac);
    ny = lerp(cy, ny, smooth_fac);
}

// 整数スナップ（にじみ・隙間防止）
nx = floor(nx);
ny = floor(ny);
camera_set_view_pos(cam, nx, ny);

// パララックス（任意）
if (bg_far != -1) layer_x(bg_far, -floor(nx * 0.50));
if (bg_mid != -1) layer_x(bg_mid, -floor(nx * 0.75));
// 縦も使うなら layer_y(..., -floor(ny * factor));
