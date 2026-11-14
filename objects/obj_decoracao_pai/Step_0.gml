// Ajusta a profundidade pela base da máscara de colisão
depth = -bbox_bottom;

if (transparente)
{
    var _jogador_atras = false;

    if (instance_exists(obj_player))
    {
        if (obj_player.y < bbox_bottom && point_in_rectangle(obj_player.x, obj_player.y, bbox_left - 10, bbox_top - 25, bbox_right + 10, bbox_bottom))
        {
            _jogador_atras = true;
        }
    }

    if (_jogador_atras)
    {
        image_alpha = lerp(image_alpha, 0.5, 0.08);
    }
    else
    {
        image_alpha = lerp(image_alpha, 1, 0.1);
    }
}
