/// obj_camera Create —— 384x224 / 比率デッドゾーン・整数スナップ・倍率拡大

// 二重配置なら自壊（安全策）
if (instance_number(object_index) > 1) { instance_destroy(); exit; }

// ===== ベース解像度（論理サイズ）=====
base_w = 384;     // 画面幅
base_h = 224;     // 画面高（16×14タイル相当）

// ===== 画面倍率（2,3…）=====
scale = 2;        // 2倍 → 出力 768×448

// ===== 追従ターゲット =====
target        = noone;
target_object = obj_player;   // 実プレイヤー名に合わせて

// ===== デッドゾーン（“帯の大きさ”を比率で指定：0〜1）=====
zone_w_ratio = 0.30;   // 横帯＝画面幅の30%（大きいほど遅く動き出す）
zone_h_ratio = 0.20;   // 縦帯＝画面高の20%

// ※ 片側だけ変えたいなら下を使う（End Step側の計算も合わせて編集）
// dead_l_ratio = 0.20;   // 左マージン比
// dead_r_ratio = 0.15;   // 右マージン比
// dead_t_ratio = 0.14;   // 上
// dead_b_ratio = 0.14;   // 下

// ===== オプション =====
follow_y       = true;   // 縦も追従（横だけなら false）
look_ahead     = 24;     // 進行方向の見越し(px) 0で無効
smooth_fac     = 1.0;    // 1.0=即追従 / 0.15などでヌルッと
lock_to_screen = false;  // 画面切替式にしたいなら true

// ===== カメラ作成 & ビューポート拡大 =====
var cam = camera_create_view(0, 0, base_w, base_h);
view_enabled    = true;
view_visible[0] = true;
view_camera[0]  = cam;

view_wport[0] = base_w * scale;   // 768
view_hport[0] = base_h * scale;   // 448
window_set_size(view_wport[0], view_wport[0] * (base_h / base_w)); // 縦横比を崩さない
display_set_gui_size(base_w, base_h);

// 初期位置をプレイヤーに合わせておく（居れば）
if (instance_exists(target_object)) {
    var p = instance_find(target_object, 0);
    var nx = clamp(p.x - base_w * 0.5, 0, room_width  - base_w);
    var ny = clamp(p.y - base_h * 0.5, 0, room_height - base_h);
    camera_set_view_pos(view_camera[0], floor(nx), floor(ny));
}

// ===== パララックス用（任意：存在すれば使う）=====
bg_far = layer_exists("BG_Far") ? layer_get_id("BG_Far") : -1;
bg_mid = layer_exists("BG_Mid") ? layer_get_id("BG_Mid") : -1;

// 倍率変更ヘルパ（任意）
function cam_set_scale(_s) {
    scale = max(1, round(_s));
    view_wport[0] = base_w * scale;
    view_hport[0] = base_h * scale;
    window_set_size(view_wport[0], view_hport[0]);
}
