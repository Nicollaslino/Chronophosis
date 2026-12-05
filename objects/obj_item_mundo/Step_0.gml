t += 4;
depth = -y;
if (aviso_cd > 0) aviso_cd--;

if (instance_exists(obj_player) && obj_player.vida > 0
    && point_distance(x, y, obj_player.x, obj_player.y) < 22)
{
    var _add = inv_add(item_id, qtd);

    if (_add > 0)
    {
        mostra_msg("Pegou: " + item_info(item_id).nome + ((_add > 1) ? " x" + string(_add) : ""));
        qtd -= _add;
        if (qtd <= 0) instance_destroy();
    }
    else if (aviso_cd <= 0)
    {
        mostra_msg("Inventario cheio!");
        aviso_cd = 60;
    }
}