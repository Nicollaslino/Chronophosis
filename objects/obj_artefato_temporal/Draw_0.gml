// S// Aura externa
draw_set_alpha(0.20);
draw_set_color(make_color_rgb(40, 150, 255));
draw_circle(x, y, ativado ? 30 : 20, false);

// Cristal
draw_set_alpha(1);

if (ativado)
{
    draw_set_color(make_color_rgb(180, 80, 255));
}
else
{
    draw_set_color(make_color_rgb(35, 100, 190));
}

draw_triangle(
    x, y - 22,
    x - 12, y,
    x + 12, y,
    false
);

draw_triangle(
    x, y + 18,
    x - 12, y,
    x + 12, y,
    false
);

// Núcleo
if (ativado)
{
    draw_set_color(make_color_rgb(255, 220, 120));
}
else
{
    draw_set_color(c_white);
}

draw_circle(x, y - 2, 5, false);

// ONDA DE ENERGIA TEMPORAL
if (ativado)
{
    var _pulso = sin(current_time * 0.1);

    var _raio1 = 28 + _pulso * 5;
    var _raio2 = 40 - _pulso * 5;
    var _raio3 = 52 + _pulso * 5;

    // Primeiro anel
    draw_set_alpha(0.8);
    draw_set_color(make_color_rgb(60, 170, 255));
    draw_circle(x, y, _raio1, true);

    // Segundo anel
    draw_set_alpha(0.55);
    draw_set_color(make_color_rgb(120, 80, 255));
    draw_circle(x, y, _raio2, true);

    // Terceiro anel
    draw_set_alpha(0.3);
    draw_set_color(make_color_rgb(50, 210, 255));
    draw_circle(x, y, _raio3, true);
}

draw_set_alpha(1);
draw_set_color(c_white);

// ===== PORTA NORTE =====
draw_set_color(make_color_rgb(145, 115, 75));
draw_rectangle(porta_x - 28, porta_y - 28, porta_x + 28, porta_y + 22, false);

draw_set_color(porta_aberta ? make_color_rgb(8, 8, 20) : make_color_rgb(90, 55, 35));
draw_rectangle(porta_x - 22, porta_y - 22, porta_x + 22, porta_y + 22, false);

if (porta_aberta)
{
    draw_set_color(make_color_rgb(60, 170, 255));
    draw_circle(porta_x, porta_y, 9, false);
}
else
{
    draw_set_color(make_color_rgb(45, 30, 20));
    draw_line(porta_x, porta_y - 22, porta_x, porta_y + 22);
}

draw_set_color(c_white);
