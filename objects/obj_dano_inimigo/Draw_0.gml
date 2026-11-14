// No evento DRAW do obj_urso:
draw_self(); // Desenha o urso normalmente

if (instance_exists(dano))
{
    draw_set_color(c_red);
    // Desenha um círculo vermelho exatamente onde o objeto de dano está
    draw_circle(dano.x, dano.y, 12, false); 
    draw_set_color(c_white);
}

