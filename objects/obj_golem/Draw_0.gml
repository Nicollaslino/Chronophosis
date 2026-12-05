// aviso vermelho antes dos ataques fortes
if (!dead)
{
    draw_set_alpha(0.3);
    draw_set_color(c_red);
    if (acao == "salto" && t <= 45) draw_circle(salto_x, salto_y - 24, 60, false);
    if (acao == "forte" && t < 45)
    {
        if (tipo == "pedra") draw_circle(x, y - 24, 90, false);
        else draw_rectangle(x, y - 54, x + 180 * lado, y + 6, false);
    }
    draw_set_alpha(1);
}

// sombra
draw_set_alpha(0.25);
draw_set_color(c_black);
draw_ellipse(x - 36, y - 8, x + 36, y + 6, false);
draw_set_alpha(1);
draw_set_color(c_white);

var _cor = is_hurt ? c_red : image_blend;
draw_sprite_ext(spr, quadro, x, y - altura, lado, 1, 0, _cor, 1);
