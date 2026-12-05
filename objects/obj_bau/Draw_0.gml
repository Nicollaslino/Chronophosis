// bau de outra epoca nao aparece
if (!na_epoca) exit;

var _x1 = x - 14;
var _x2 = x + 14;
var _y2 = y;
var _y1 = y - 20;

// sombra
draw_set_alpha(0.3);
draw_set_color(c_black);
draw_ellipse(_x1 - 2, _y2 - 4, _x2 + 2, _y2 + 4, false);
draw_set_alpha(1);

// corpo
draw_set_color(make_color_rgb(110, 70, 35));
draw_rectangle(_x1, _y1 + 8, _x2, _y2, false);

if (aberto)
{
    draw_set_color(c_black);                                  // interior
    draw_rectangle(_x1 + 2, _y1 + 8, _x2 - 2, _y1 + 12, false);
    draw_set_color(make_color_rgb(140, 90, 45));              // tampa levantada
    draw_rectangle(_x1, _y1 - 8, _x2, _y1, false);
    draw_set_color(c_black);
    draw_rectangle(_x1, _y1 - 8, _x2, _y1, true);
}
else
{
    draw_set_color(make_color_rgb(140, 90, 45));              // tampa fechada
    draw_rectangle(_x1, _y1, _x2, _y1 + 8, false);
    draw_set_color(c_yellow);                                 // fechadura
    draw_rectangle(x - 2, _y1 + 5, x + 2, _y1 + 11, false);
}

draw_set_color(c_black);
draw_rectangle(_x1, _y1 + 8, _x2, _y2, true);

// "!" quando dá para abrir
if (!aberto && !menu_aberto() && jogador_perto(x, y))
{
    draw_set_halign(fa_center);
    draw_set_color(c_white);
    draw_text(x, _y1 - 22, "!");
    draw_set_halign(fa_left);
}
draw_set_color(c_white);