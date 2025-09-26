/// obj_player Draw —— 本体＋頭上にHP/MPの5分割ゲージ

// 1) 先に本体
draw_self();

// 5分割バーを描く：各マスを黒で縁取り＋中身を塗る
function draw_segment_bar(_cx, _y, _segments, _fill_ratio, _w, _h, _gap, _pad, _col_on, _col_off, _col_frame)
{
    var seg_on  = clamp(round(_segments * _fill_ratio), 0, _segments);
    var total_w = _segments * _w + (_segments - 1) * _gap + _pad * 2;
    var left    = _cx - total_w / 2;
    var top     = _y;

    for (var i = 0; i < _segments; i++) {
        var sx = left + _pad + i * (_w + _gap);
        var sy = top  + _pad;

        // 1) 黒い縁取り（枠だけ）
        draw_set_color(_col_frame);
        draw_rectangle(sx, sy, sx + _w, sy + _h, true);   // ← true = 枠だけ

        // 2) 中身を塗る（上下の黒ラインを出さない塗り方）
        draw_set_color(i < seg_on ? _col_on : _col_off);
        draw_rectangle(sx + 1, sy, sx + _w - 1, sy + _h, false); // ← false = 塗りつぶし
    }
}


// ===== 頭の上を基準にする =====
// ※ Origin が Bottom-Center 前提。キャンバスサイズは全モーションで統一済みが前提。
var spr_h  = sprite_get_height(sprite_index) * abs(image_yscale);
var head_y = y - spr_h;            // 見た目スプライトの最上端
var base_x = x;
var base_y = head_y - g_offset_up; // ここにHPを描く。値を大きくするとさらに上
var row_h  = (g_seg_h + g_pad * 2); // ★不足していた行（下段の縦オフセット用）

// ★上段＝HP（緑）
draw_segment_bar(
    base_x, base_y,
    g_segments, hp / hp_max,
    g_seg_w, g_seg_h, g_gap, g_pad,
    col_hp_on, col_off, col_frame
);

// ★下段＝MP（赤）
draw_segment_bar(
    base_x, base_y + (row_h + g_row_space),
    g_segments, mp / mp_max,
    g_seg_w, g_seg_h, g_gap, g_pad,
    col_mp_on, col_off, col_frame
);
