// Define a cor conforme o cristal
var _cor;

switch (ordem)
{
    case 1:
        _cor = make_color_rgb(40, 150, 255);
    break;

    case 2:
        _cor = make_color_rgb(170, 70, 230);
    break;

    case 3:
        _cor = make_color_rgb(50, 220, 110);
    break;
}

// No passado, os cristais estão iluminados
if (global.no_passado)
{
    draw_set_color(make_color_rgb(90, 80, 65));
    draw_rectangle(x - 10, y + 8, x + 10, y + 13, false);

    draw_set_color(_cor);
    draw_triangle(x, y - 14, x - 9, y, x + 9, y, false);
    draw_triangle(x, y - 14, x - 9, y, x, y + 12, false);
    draw_triangle(x, y - 14, x + 9, y, x, y + 12, false);

    // Número que revela a sequência
    draw_set_color(c_white);
    draw_text(x - 3, y + 16, string(ordem));
}
else
{
    if (ativado)
    {
        draw_set_color(_cor);
        draw_circle(x, y, 8, false);
    }
    else
    {
        draw_set_color(make_color_rgb(65, 65, 70));
        draw_circle(x, y, 8, false);
    }
}