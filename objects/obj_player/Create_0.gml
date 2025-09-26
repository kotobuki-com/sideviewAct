/// obj_player Create

// --- 基本 ---
hsp = 0; vsp = 0;
movespeed = 2;   // 地上の歩行: 2px/フレーム
grav      = 0.5; // 重力
jump      = -8;  // 初速: 約4タイル(=64px)のジャンプ高さ

face_dir  = 1;     // 1=右, -1=左
on_ground = false;

// --- 等倍表示（左右反転込み）---
image_xscale = face_dir; // ±1
image_yscale = 1;

// --- 射撃 ---
shoot_cooldown = 0;  // 0で発射可
shoot_interval = 6;  // 連射間隔（フレーム）
shoot_hold     = 6;  // 構えポーズ維持
shoot_timer    = 0;

// --- 走り：通常 3枚アニメ ---
spr_run1 = spr_pl_run1;
spr_run2 = spr_pl_run2;
spr_run3 = spr_pl_run3;
run_spr[0] = spr_run1;
run_spr[1] = spr_run2;
run_spr[2] = spr_run3;
run_idx   = 0;
run_span  = 6;   // 小さいほど速い
run_timer = 0;

// --- 走りショット：2枚アニメ（従来通り）---
spr_run_shot1 = spr_pl_run_shot1;
spr_run_shot2 = spr_pl_run_shot2;
run_shot_swap       = 0;  // 0/1 トグル
run_shot_swap_span  = 6;
run_shot_swap_timer = 0;

// --- 他スプライト ---
spr_idle       = spr_pl_idle;
spr_idle_shot  = spr_pl_idle_shot;
spr_jump       = spr_pl_jump;
spr_jump_shot  = spr_pl_jump_shot;

// --- マズル（右向き基準の発射位置）---
muzzle_xoff = 12;
muzzle_yoff = -2;

// --- 初期見た目 ---
sprite_index = spr_idle;
image_speed  = 0;

// 当たり判定を共通マスクに固定
mask_index = spr_pl_mask;

// 発射口の微調整（ドット数、スプライト原寸基準）
muzzle_yoff_adj = 4;  // 例: 1にすると、2倍表示では見た目で2px下がる

// ===== Gamepad設定 =====
pad = -1;
deadzone = 0.35; // スティックの遊び（0.2〜0.4で好み調整）

// 最初に見つかったパッドを使う
for (var i = 0; i < 8; i++) {
    if (gamepad_is_connected(i)) { pad = i; break; }
}


/// obj_player Create（ゲージ追加）

// 頭上に置くオフセット（+でさらに上へ）
g_offset_up = 6;   // 好みで 4〜10 あたり

// ステータス
hp_max = 5; hp = 5;
mp_max = 5; mp = 5;

// ゲージ見た目（調整用）
g_segments   = 5;   // 5分割
g_seg_w      = 7;   // 1セグメントの幅
g_seg_h      = 3;   // 高さ
g_gap        = 1;   // セグメント間の隙間
g_pad        = 1;   // 外枠パディング
g_row_space  = 0;   // HP と MP の間隔
g_offset_y   = 8;   // 足元から下方向にどれだけ離す（+で下）

// 色（RGBで指定）
var hp_r = 121,   hp_g = 212, hp_b = 50;   // HP = 緑
var mp_r = 196, mp_g = 42,  mp_b = 72;  // MP = 赤

col_hp_on = make_color_rgb(hp_r, hp_g, hp_b);
col_mp_on = make_color_rgb(mp_r, mp_g, mp_b);
col_off   = make_color_rgb(40,40,40);   // 消灯
col_frame = make_color_rgb(0,0,0);      // 枠（黒）



