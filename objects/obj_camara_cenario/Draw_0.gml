// FUNDO DA CÂMARA
draw_set_color(make_color_rgb(18, 17, 27));
draw_rectangle(0, 0, 640, 480, false);

// PISO DE PEDRA
for (var _y = 32; _y < 448; _y += 32)
{
    for (var _x = 32; _x < 608; _x += 32)
    {
        draw_set_color(make_color_rgb(55, 51, 53));

        draw_rectangle(
            _x, _y,
            _x + 31, _y + 31,
            false
        );

        draw_set_color(make_color_rgb(72, 66, 65));

        draw_rectangle(
            _x, _y,
            _x + 31, _y + 31,
            true
        );
    }
}

// =================================
// PAREDES DA CAMARA
// =================================

// Parede superior
draw_set_color(make_color_rgb(75, 62, 58));
draw_rectangle(0, 0, 640, 32, false);

// Parede inferior
draw_rectangle(0, 448, 640, 480, false);

// Parede esquerda
draw_rectangle(0, 0, 32, 480, false);

// Parede direita
draw_rectangle(608, 0, 640, 480, false);

// Detalhes das paredes
draw_set_color(make_color_rgb(120, 95, 72));

draw_rectangle(0, 28, 640, 32, false);
draw_rectangle(0, 448, 640, 452, false);
draw_rectangle(28, 0, 32, 480, false);
draw_rectangle(608, 0, 612, 480, false);

// Moldura interna
draw_set_color(make_color_rgb(95, 78, 68));
draw_rectangle(32, 32, 608, 448, true);

// =================================
// PILARES ANTIGOS
// =================================

var _pilar_x = [80, 560, 80, 560];
var _pilar_y = [80, 80, 400, 400];

for (var _i = 0; _i < 4; _i++)
{
    var _px = _pilar_x[_i];
    var _py = _pilar_y[_i];

    // Sombra
    draw_set_color(make_color_rgb(10, 9, 15));
    draw_rectangle(
        _px - 19, _py - 15,
        _px + 19, _py + 19,
        false
    );

    // Base do pilar
    draw_set_color(make_color_rgb(85, 72, 65));
    draw_rectangle(
        _px - 16, _py - 16,
        _px + 16, _py + 16,
        false
    );

    // Corpo
    draw_set_color(make_color_rgb(125, 105, 88));
    draw_rectangle(
        _px - 11, _py - 11,
        _px + 11, _py + 11,
        false
    );

    // Detalhe central
    draw_set_color(make_color_rgb(65, 55, 55));
    draw_rectangle(
        _px - 4, _py - 4,
        _px + 4, _py + 4,
        false
    );

    // Brilho temporal
    draw_set_color(make_color_rgb(45, 130, 180));
    draw_circle(_px, _py, 3, false);
}

// =================================
// ALTAR TEMPORAL
// =================================

// Sombra
draw_set_color(make_color_rgb(8, 8, 15));
draw_ellipse(250, 190, 390, 310, false);

// Base externa
draw_set_color(make_color_rgb(75, 65, 65));
draw_ellipse(250, 185, 390, 295, false);

// Anel intermediário
draw_set_color(make_color_rgb(120, 95, 75));
draw_ellipse(265, 195, 375, 285, true);

// Plataforma central
draw_set_color(make_color_rgb(55, 55, 70));
draw_ellipse(280, 205, 360, 275, false);

// Símbolo temporal
draw_set_color(make_color_rgb(40, 150, 220));
draw_circle(320, 240, 24, false);

draw_set_color(make_color_rgb(100, 210, 255));
draw_circle(320, 240, 12, false);

// Núcleo
draw_set_color(make_color_rgb(190, 235, 255));
draw_circle(320, 240, 5, false);


// RESTAURA A COR
draw_set_color(c_white);