if (ativado)
{
    draw_set_alpha(0.9);

    draw_set_color(make_color_rgb(15, 18, 35));
    draw_rectangle(130, 35, 510, 85, false);

    draw_set_alpha(1);

    draw_set_color(make_color_rgb(100, 200, 255));
    draw_rectangle(130, 35, 510, 85, true);

    draw_set_color(c_white);
    draw_text(155, 53, "O ARTEFATO DESPERTOU!");

    draw_set_color(c_white);
}