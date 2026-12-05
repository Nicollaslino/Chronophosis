if (indice >= array_length(linhas)) exit;

draw_set_font(-1); // troque pela sua fonte se quiser
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _x1 = 40;
var _x2 = _gw - 40;
var _y2 = _gh - 20;
var _y1 = _y2 - 150;
var _esc = 1.2;

// caixa
draw_set_alpha(0.85);
draw_set_color(c_black);
draw_rectangle(_x1, _y1, _x2, _y2, false);
draw_set_alpha(1);
draw_set_color(c_white);
draw_rectangle(_x1, _y1, _x2, _y2, true);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _ty = _y1 + 16;

// nome de quem fala
if (nome != "")
{
    draw_set_color(c_aqua);
    draw_text_transformed(_x1 + 20, _ty, nome, _esc, _esc, 0);
    _ty += 30;
}

// texto com efeito de digitação
draw_set_color(c_white);
var _parte = string_copy(linhas[indice], 1, floor(texto_visivel));
draw_text_ext_transformed(_x1 + 20, _ty, _parte, 24, (_x2 - _x1 - 40) / _esc, _esc, _esc, 0);

// indicador "continuar"
if (texto_visivel >= string_length(linhas[indice]))
{
    if ((current_time div 400) mod 2 == 0)
    {
        draw_set_color(c_yellow);
        draw_triangle(_x2 - 32, _y2 - 28, _x2 - 16, _y2 - 28, _x2 - 24, _y2 - 16, false);
    }
}

draw_set_halign(fa_left);
draw_set_color(c_white);
draw_set_alpha(1);
