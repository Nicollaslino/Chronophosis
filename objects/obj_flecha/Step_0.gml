if (menu_aberto()) exit;

x += lengthdir_x(vel, angulo);
y += lengthdir_y(vel, angulo);
percorrido += vel;
depth = -y;

var _alvo = collision_circle(x, y, 8, obj_inimigo_pai, false, true);
if (_alvo != noone && !_alvo.dead)
{
    with (_alvo)
    {
        lida_dano(other.dano, 1);
        is_hurt  = true;
        alarm[0] = 15;
        kb_x = lengthdir_x(4, other.angulo);
        kb_y = lengthdir_y(4, other.angulo);
    }
    instance_destroy();
    exit;
}

if (collision_circle(x, y, 4, obj_colisao_pai, false, true) != noone || percorrido >= alcance)
{
    instance_destroy();
}
