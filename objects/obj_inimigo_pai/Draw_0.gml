draw_sprite_ext(sprite_index, image_index, x, y, xscale, image_yscale, image_angle, image_blend, image_alpha);
if (is_hurt) 
{
    //O sprite atual do inimigo fica vermelho
    draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, c_red, 1);
} else 
{
    draw_self(); // Desenha normalmente
}
