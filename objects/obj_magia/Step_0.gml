if (menu_aberto()) exit;

t++;
x += lengthdir_x(vel, angulo);
y += lengthdir_y(vel, angulo);
percorrido += vel;
depth = -y;

var _alvo = collision_circle(x, y, 12, obj_inimigo_pai, false, true);
if (_alvo != noone && !_alvo.dead)
{
    with (_alvo)
    {
		elem_golpe = other.tipo;
        lida_dano(other.dano, 2);
        is_hurt  = true;
        alarm[0] = 15;
        kb_x = lengthdir_x(3, other.angulo);
        kb_y = lengthdir_y(3, other.angulo);

        var _fps = game_get_speed(gamespeed_fps);

        // FOGO: só queimadura, e só com o nó Queimadura comprado
        if (other.tipo == "fogo")
        {
            if (other.efeito >= 1)
            {
                if (queimando <= 0) queima_tick = _fps * 7;   // 1º dano daqui a 7 s
                queimando = _fps * 21;                        // dura 21 s (3 danos)
            }
        }

        // GELO: só aqui entram resfriamento e congelamento
        if (other.tipo == "gelo")
        {
            if (other.resfria >= 1)
            {
                var _tempos = [1, 3, 5, 5];       // segundos: [só o nó, Gelo 1, Gelo 2] (Gelo max = 2)
                resfriado = max(resfriado, _fps * _tempos[min(other.nivel, 3)]);
            }

            if (other.efeito >= 1) congelado = max(congelado, _fps * 2);
        }
    }
	if (instance_exists(obj_screenshake)) obj_screenshake.valor += 3;
    instance_destroy();
    exit;
}   // <- fecha o if (acertou)

// parede/água ou alcance máximo
if (collision_circle(x, y, 6, obj_colisao_pai, false, true) != noone || percorrido >= alcance)
{
    instance_destroy();
}
