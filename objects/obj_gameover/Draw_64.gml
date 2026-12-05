var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

draw_set_font(-1);
draw_set_alpha(alpha);
draw_set_color(c_black);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(c_red);
draw_text_transformed(_gw / 2, _gh * 0.30, "GAME OVER", 4, 4, 0);

draw_set_color(c_ltgray);
draw_text(_gw / 2, _gh * 0.30 + 70, "Voce chegou ao nivel " + string(global.nivel));

if (espera <= 0)
{
    for (var i = 0; i < array_length(opcoes); i++)
    {
        draw_set_color((i == sel) ? c_yellow : c_gray);
        draw_text_transformed(_gw / 2, _gh * 0.55 + i * 44, ((i == sel) ? "> " : "") + opcoes[i], 1.5, 1.5, 0);
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
