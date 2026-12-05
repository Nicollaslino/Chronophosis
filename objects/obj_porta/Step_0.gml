if (usada || destino == noone || menu_aberto()) exit;

if (instance_exists(obj_player) && obj_player.vida > 0
    && point_in_rectangle(obj_player.x, obj_player.y, x - meia_larg, y - 20, x + meia_larg, y + 22))
{
    usada = true;
    global.entrada_room = destino;
    global.entrada_x    = dest_x;
    global.entrada_y    = dest_y;
    room_goto(destino);
}