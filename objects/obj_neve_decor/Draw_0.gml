switch (tipo)
{
    case "chao":
        draw_set_color(make_color_rgb(222, 232, 242));
        draw_rectangle(x, y, x + w, y + h, false);

        // marcas na neve, sempre nos mesmos lugares
        draw_set_color(make_color_rgb(200, 214, 232));
        for (var i = 0; i < 260; i++)
        {
            var _px = x + (i * 137) mod w;
            var _py = y + (i * 241) mod h;
            draw_rectangle(_px, _py, _px + 5, _py + 1, false);
        }
    break;

    case "rocha":
        draw_set_color(make_color_rgb(92, 100, 122));
        draw_rectangle(x, y, x + w - 1, y + h - 1, false);

        // picos com neve no topo
        for (var _yy = y; _yy < y + h; _yy += 48)
        {
            for (var _xx = x; _xx < x + w; _xx += 48)
            {
                draw_set_color(make_color_rgb(120, 130, 154));
                draw_triangle(_xx + 24, _yy + 4, _xx + 2, _yy + 44, _xx + 46, _yy + 44, false);
                draw_set_color(c_white);
                draw_triangle(_xx + 24, _yy + 4, _xx + 15, _yy + 20, _xx + 33, _yy + 20, false);
            }
        }
    break;

    case "pinheiro":
        draw_set_color(make_color_rgb(95, 65, 45));
        draw_rectangle(x - 4, y - 12, x + 4, y, false);

        for (var i = 0; i < 3; i++)
        {
            var _base = y - 10 - i * 14;
            var _meia = w / 2 - i * 4;
            draw_set_color(make_color_rgb(45, 95, 85));
            draw_triangle(x, _base - 26, x - _meia, _base, x + _meia, _base, false);
        }
        draw_set_color(c_white);
        draw_triangle(x, y - h, x - 6, y - h + 11, x + 6, y - h + 11, false);
    break;
}

draw_set_color(c_white);
