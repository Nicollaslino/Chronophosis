if (menu_aberto()) exit;

x += lengthdir_x(vel, angulo);
y += lengthdir_y(vel, angulo);
percorrido += vel;
depth = -y;

// Acertou o jogador
if (instance_exists(obj_player) && obj_player.vida > 0
    && collision_circle(x, y, 6, obj_player, false, true) != noone)
{
    var _dano = dano;
    var _ax = x;
    var _ay = y;

    with (obj_player)
    {
        lida_dano(_dano, 1, _ax, _ay);
    }

    instance_destroy();
    exit;
}

// Parede ou fim do alcance
if (collision_circle(x, y, 4, obj_colisao_pai, false, true) != noone || percorrido >= alcance)
{
    instance_destroy();
}
