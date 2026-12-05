if (!aberta)
{
    // ESTRUTURA DE PEDRA
    draw_set_color(make_color_rgb(75, 65, 60));
    draw_rectangle(x - 24, y - 24, x + 24, y + 24, false);

    // INTERIOR DA PORTA
    draw_set_color(make_color_rgb(25, 23, 32));
    draw_rectangle(x - 16, y - 16, x + 16, y + 20, false);

    // MOLDURA
    draw_set_color(make_color_rgb(145, 115, 75));
    draw_rectangle(x - 17, y - 17, x + 17, y + 21, true);

    // SÍMBOLOS DOS CRISTAIS
    draw_set_color(make_color_rgb(40, 150, 255));
    draw_circle(x - 10, y - 5, 3, false);

    draw_set_color(make_color_rgb(170, 70, 230));
    draw_circle(x, y - 5, 3, false);

    draw_set_color(make_color_rgb(50, 220, 110));
    draw_circle(x + 10, y - 5, 3, false);
}
else
{
    // PASSAGEM ABERTA
    draw_set_color(make_color_rgb(65, 55, 50));
    draw_rectangle(x - 24, y - 24, x + 24, y + 24, false);

    // INTERIOR ESCURO
    draw_set_color(make_color_rgb(8, 8, 20));
    draw_rectangle(x - 16, y - 20, x + 16, y + 22, false);

    // BRILHO TEMPORAL
    draw_set_color(make_color_rgb(40, 100, 180));
    draw_circle(x, y - 4, 5, false);

    // MOLDURA ABERTA
    draw_set_color(make_color_rgb(145, 115, 75));
    draw_rectangle(x - 21, y - 22, x + 21, y + 23, true);
}

draw_set_color(c_white);