var _inf = item_info(item_id);
var _by  = y + sin(degtorad(t)) * 3;     // flutua

draw_set_alpha(0.3);
draw_set_color(c_black);
draw_ellipse(x - 7, y + 4, x + 7, y + 8, false);
draw_set_alpha(1);

desenha_icone_item(item_id, x, _by - 12, 0.55);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);