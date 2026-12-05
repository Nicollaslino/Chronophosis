var _cor_a = (tipo == "fogo") ? c_red    : c_blue;
var _cor_b = (tipo == "fogo") ? c_orange : c_aqua;
var _r     = 8 + sin(t * 0.5) * 2;

draw_set_alpha(0.25);
draw_set_color(_cor_a);
draw_circle(x - lengthdir_x(10, angulo), y - lengthdir_y(10, angulo), _r * 0.8, false);
draw_circle(x - lengthdir_x(20, angulo), y - lengthdir_y(20, angulo), _r * 0.6, false);
draw_set_alpha(0.6);
draw_circle(x, y, _r + 3, false);
draw_set_alpha(1);
draw_set_color(_cor_b);
draw_circle(x, y, _r, false);
draw_set_color(c_white);
draw_circle(x, y, _r * 0.4, false);