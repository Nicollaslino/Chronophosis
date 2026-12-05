var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
draw_set_font(-1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// barra de vida (uma para cada golem)
if (!dead)
{
    var _bx = _gw / 2;
    var _by = (tipo == "pedra") ? 40 : 85;

    draw_set_color(c_black);
    draw_rectangle(_bx - 202, _by - 2, _bx + 202, _by + 12, false);
    draw_set_color((tipo == "pedra") ? c_orange : c_aqua);
    draw_rectangle(_bx - 200, _by, _bx - 200 + 400 * clamp(vida / vida_max, 0, 1), _by + 10, false);
    draw_set_color(c_white);
    draw_text(_bx, _by - 14, nome + "  (fraco contra " + fraqueza + ")");
}

// tela final
if (vitoria)
{
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, _gh, false);

    draw_set_color(c_yellow);
    draw_text_transformed(_gw / 2, _gh * 0.35, "PARABENS!", 4, 4, 0);
    draw_set_color(c_white);
    draw_text_transformed(_gw / 2, _gh * 0.50, "Voce completou o jogo", 2, 2, 0);
    draw_text_transformed(_gw / 2, _gh * 0.60, "Obrigado por jogar!", 2, 2, 0);
    draw_set_color(c_ltgray);
    draw_text(_gw / 2, _gh * 0.80, "Aperte ENTER para voltar ao menu");
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
