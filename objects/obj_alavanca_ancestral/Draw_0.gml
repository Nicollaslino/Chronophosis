if (!global.no_passado) exit;
if (global.no_passado)
{
    // BASE DE PEDRA
    draw_set_color(make_color_rgb(75, 65, 55));
    draw_rectangle(x - 8, y + 3, x + 8, y + 8, false);

    // HASTE
    draw_set_color(make_color_rgb(150, 150, 145));
    draw_rectangle(x - 2, y - 7, x + 2, y + 4, false);

    // PUXADOR
    draw_set_color(make_color_rgb(180, 115, 45));
    draw_circle(x, y - 9, 4, false);
}
else
{
    // BASE DE PEDRA DESTRUÍDA
    draw_set_color(make_color_rgb(65, 55, 50));
    draw_rectangle(x - 8, y + 3, x + 8, y + 8, false);

    // HASTE QUEBRADA
    draw_set_color(make_color_rgb(100, 100, 95));
    draw_rectangle(x + 1, y - 2, x + 7, y + 3, false);

    // PUXADOR CAÍDO
    draw_set_color(make_color_rgb(120, 85, 50));
    draw_circle(x + 7, y - 3, 3, false);
}

draw_set_color(c_white);