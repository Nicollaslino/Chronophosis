// Estrutura do mural
draw_set_color(make_color_rgb(65, 53, 48));
draw_rectangle(x - 65, y - 35, x + 65, y + 35, false);

// Superfície
draw_set_color(make_color_rgb(105, 87, 69));
draw_rectangle(x - 58, y - 28, x + 58, y + 28, false);

// Borda
draw_set_color(make_color_rgb(155, 125, 85));
draw_rectangle(x - 58, y - 28, x + 58, y + 28, true);

// Símbolo central
draw_set_color(make_color_rgb(45, 145, 190));
draw_circle(x, y, 12, true);

draw_set_color(make_color_rgb(190, 210, 220));
draw_circle(x, y, 5, true);

// Inscrições laterais
draw_set_color(make_color_rgb(45, 40, 38));

for (var _i = 0; _i < 4; _i++)
{
    draw_line(
        x - 43, y - 18 + _i * 10,
        x - 23, y - 18 + _i * 10
    );

    draw_line(
        x + 23, y - 18 + _i * 10,
        x + 43, y - 18 + _i * 10
    );
}

draw_set_color(c_white);