// sombra
draw_set_alpha(0.3);
draw_set_color(c_black);
draw_ellipse(x - 18, y - 4, x + 18, y + 6, false);
draw_set_alpha(1);

// pedras em volta
draw_set_color(c_gray);
for (var i = 0; i < 7; i++)
{
    var _a = i * (360 / 7);
    draw_circle(x + lengthdir_x(15, _a), y - 2 + lengthdir_y(6, _a), 3, false);
}

// toras cruzadas
draw_set_color(make_color_rgb(95, 58, 28));
draw_line_width(x - 13, y - 1, x + 11, y - 11, 5);
draw_line_width(x + 13, y - 1, x - 11, y - 11, 5);

if (!usada)
{
    // apagada: cinzas
    draw_set_color(make_color_rgb(55, 55, 55));
    draw_circle(x, y - 7, 5, false);
}
else
{
    // acesa: chamas tremulando
    var _t = current_time / 1000;
    var _f = 1 + sin(_t * 12) * 0.12 + sin(_t * 7.3) * 0.08;

    draw_set_alpha(0.14);
    draw_set_color(c_orange);
    draw_circle(x, y - 14, 42 * _f, false);   // brilho no chão
    draw_set_alpha(1);

    draw_set_color(c_red);
    draw_triangle(x - 11, y - 8, x + 11, y - 8, x + sin(_t * 9)  * 3,   y - 36 * _f, false);
    draw_set_color(c_orange);
    draw_triangle(x - 8,  y - 8, x + 8,  y - 8, x + sin(_t * 11) * 2.5, y - 28 * _f, false);
    draw_set_color(c_yellow);
    draw_triangle(x - 4,  y - 8, x + 4,  y - 8, x + sin(_t * 13) * 1.5, y - 18 * _f, false);
}

// "!" quando dá para usar
if (!usada && !menu_aberto() && jogador_perto(x, y))
{
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_text(x, y - 50, "!");
    draw_set_halign(fa_left);
}
draw_set_color(c_white);
