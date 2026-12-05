if (!aberta)
{
    draw_set_color(make_color_rgb(90, 55, 35));

    draw_rectangle(
        x - largura / 2,
        y - altura / 2,
        x + largura / 2,
        y + altura / 2,
        false
    );

    // Detalhes da porta
    draw_set_color(make_color_rgb(160, 120, 65));

    draw_rectangle(
        x - largura / 2 + 5,
        y - altura / 2 + 5,
        x + largura / 2 - 5,
        y + altura / 2 - 5,
        true
    );

    draw_set_color(c_white);
}