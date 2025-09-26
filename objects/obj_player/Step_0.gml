/// obj_player Step —— 1px刻み衝突・段差乗り越え・走り3枚・等倍表示

// ===== 入力と向き =====
// --- キーボード ---
var k_move  = keyboard_check(vk_right) - keyboard_check(vk_left);
var jump_p  = keyboard_check_pressed(vk_space);
var shoot_p = keyboard_check_pressed(ord("Z"));

// --- パッド（接続されていれば上書き/合流）---
var pad_move = 0;
if (pad != -1 && gamepad_is_connected(pad)) {
    var ax = gamepad_axis_value(pad, gp_axislh);
    if (abs(ax) >= deadzone) pad_move = sign(ax);

    if (gamepad_button_check(pad, gp_padr)) pad_move = 1;
    if (gamepad_button_check(pad, gp_padl)) pad_move = -1;

    jump_p  = jump_p  || gamepad_button_check_pressed(pad, gp_face1);
    shoot_p = shoot_p || gamepad_button_check_pressed(pad, gp_face2)
                       || gamepad_button_check_pressed(pad, gp_face3);
}

// --- 最終的な左右入力（どちらかが非ゼロならそれを採用）---
var input = (k_move != 0) ? k_move : pad_move;

// 向き反映（等倍表示）
if (input != 0) {
    face_dir     = (input > 0) ? 1 : -1;
    image_xscale = face_dir; // ±1
    image_yscale = 1;
}

// ===== 速度更新 =====
var intended_hsp = input * movespeed; // ← 実際の移動に使う予定速度
vsp += grav;

// ===== 横移動（1px刻み・段差乗り越え付き）=====
var prev_x = x; // ★ 実移動量をあとで hsp に反映するため
if (intended_hsp != 0) {
    var sx = sign(intended_hsp);
    var steps_x = abs(intended_hsp);

    var step_height = 2; // 小段差の許容（1〜2px 推奨）

    repeat (steps_x) {
        if (!place_meeting(x + sx, y, obj_solid)) {
            x += sx;
        } else {
            // 段差を上って進めるか
            var climbed = false;
            for (var i = 1; i <= step_height; i++) {
                if (!place_meeting(x,      y - i, obj_solid)
                &&  !place_meeting(x + sx, y - i, obj_solid)) {
                    y -= i;
                    x += sx;
                    climbed = true;
                    break;
                }
            }
            if (!climbed) break; // 乗り越え不可なら停止
        }
    }
}
// ★ カメラ用の look-ahead が気持ちよくなるよう、hsp は「このフレームの実移動量」に更新
hsp = x - prev_x;

// ===== 縦移動（1px刻み・シンプル）=====
if (vsp != 0) {
    var sy = sign(vsp);
    var steps_y = abs(vsp);
    repeat (steps_y) {
        if (!place_meeting(x, y + sy, obj_solid)) {
            y += sy;
        } else {
            vsp = 0; // 当たったら速度打ち切り
            break;
        }
    }
}

// ===== 接地判定（移動後）=====
on_ground = place_meeting(x, y + 1, obj_solid);

// ===== ジャンプ（Space / パッドA）=====
if (jump_p && on_ground) {
    vsp = jump;
    on_ground = false;
}

// ===== タイマー更新 =====
if (shoot_cooldown > 0) shoot_cooldown--;
if (shoot_timer    > 0) shoot_timer--;

// ===== 射撃（Z / パッドB or X）=====
if (shoot_p && shoot_cooldown <= 0) {
    var dir_sign = (face_dir > 0) ? 1 : -1;
    var spawn_x  = x + muzzle_xoff * dir_sign;
    var spawn_y  = y + (muzzle_yoff + muzzle_yoff_adj) * image_yscale; // 等倍ならそのまま

    var b = instance_create_layer(spawn_x, spawn_y, "Instances", obj_bullet);
    // b.sprite_index = spr_bullet; // スプライトを固定したいなら有効化
    b.direction   = (face_dir > 0) ? 0 : 180;
    b.speed       = 4;
    b.image_angle = b.direction;

    shoot_cooldown = shoot_interval;
    shoot_timer    = shoot_hold;

    // 走りショットの交互タイマー
    run_shot_swap_timer = max(1, run_shot_swap_span);
    run_shot_swap ^= 1;
}

// ===== スプライト選択（優先度：空中 > 走り > 停止）=====
var is_running = (abs(input) > 0);

if (!on_ground) {
    if (shoot_timer > 0) {
        if (sprite_index != spr_jump_shot) { sprite_index = spr_jump_shot; image_speed = 0; }
    } else {
        if (sprite_index != spr_jump) { sprite_index = spr_jump; image_speed = 0; }
    }

} else if (is_running) {
    if (shoot_timer > 0) {
        // 走りショット：2枚交互（地上でのみ進める）
        if (--run_shot_swap_timer <= 0) {
            run_shot_swap_timer = max(1, run_shot_swap_span);
            run_shot_swap ^= 1;
        }
        var spr_rs = (run_shot_swap == 0) ? spr_run_shot1 : spr_run_shot2;
        if (sprite_index != spr_rs) { sprite_index = spr_rs; image_speed = 0; }

    } else {
        // 走り：3枚ループ（地上でのみ進める）
        if (--run_timer <= 0) {
            run_timer = max(1, run_span);
            run_idx   = (run_idx + 1) mod 3; // 0→1→2→0…
        }
        var spr_r = run_spr[run_idx];
        if (sprite_index != spr_r) { sprite_index = spr_r; image_speed = 0; }
    }

} else {
    // 停止
    if (shoot_timer > 0) {
        if (sprite_index != spr_idle_shot) { sprite_index = spr_idle_shot; image_speed = 0; }
    } else {
        if (sprite_index != spr_idle) { sprite_index = spr_idle; image_speed = 0; }
    }
}

// ===== デバッグ（HP/MP）=====
if (keyboard_check_pressed(ord("H"))) hp = clamp(hp - 1, 0, hp_max);
if (keyboard_check_pressed(ord("J"))) hp = clamp(hp + 1, 0, hp_max);
if (keyboard_check_pressed(ord("N"))) mp = clamp(mp - 1, 0, mp_max);
if (keyboard_check_pressed(ord("M"))) mp = clamp(mp + 1, 0, mp_max);
