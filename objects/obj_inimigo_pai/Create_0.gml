event_inherited();
meu_tempo = "presente";

if (layer_exists(layer))
{
    var _nome_camada = layer_get_name(layer);

    if (_nome_camada == "inimigos_passado")
    {
        meu_tempo = "passado";
    }
    else if (_nome_camada == "inimigos_presente")
    {
        meu_tempo = "presente";
    }
}


dano = noone
dano_valor = 1;

xscale = 1;
dead = false;
is_hurt = false;

//poise atual
poise = poise_max;

lida_dano = function(_dano = 1, _poise = 1)
{
	//Tirando a vida
	vida -= _dano;
	
	//Diminuindo o poise
	poise = max(poise - _poise, 0);
	
	//Minha condição para mudar de estado
	//O inimigo só vai para o estado de hurt se o meu poise foi zerado
	if(poise <= 0 or estado_atual != estado_attack)
	{
	   //Vou para o estado de hurt
	   troca_estado(estado_hurt);
	}
}
kb_x = 0;
kb_y = 0;


//Iniciando estado padrão em todos os inimigos
estado_idle = new estado()
estado_walk = new estado()
estado_attack = new estado()
estado_hurt = new estado()
estado_death = new estado()


usa_comportamento_direto = false;

slime_saltando = false;
slime_timer_salto = 0;
slime_duracao_salto = 18;

slime_inicio_x = x;
slime_inicio_y = y;
slime_destino_x = x;
slime_destino_y = y;

// Verifica se o destino pertence ao chão da caverna
tile_valido = function(_px, _py)
{
    if (!variable_global_exists("caverna_passagens"))
        return false;

    var _col = floor(_px / 16) - global.caverna_x0;
    var _lin = floor(_py / 16) - global.caverna_y0;

    if (_col < 0 || _col >= global.caverna_larg)
        return false;

    if (_lin < 0 || _lin >= global.caverna_alt)
        return false;

        return global.caverna_passagens[
        _lin * global.caverna_larg + _col
    ];
};
slime_comportamento = function()
{
    if (dead || is_hurt || congelado > 0)
        return;

    if (slime_saltando)
    {
        slime_timer_salto--;

        var _p = clamp(
            1 - slime_timer_salto / slime_duracao_salto,
            0, 1
        );

        x = lerp(slime_inicio_x, slime_destino_x, _p);
        y = lerp(slime_inicio_y, slime_destino_y, _p);

        if (slime_timer_salto <= 0)
        {
            x = slime_destino_x;
            y = slime_destino_y;
            slime_saltando = false;
        }

        return;
    }

    if (!instance_exists(obj_player) || obj_player.vida <= 0)
        return;

    var _dx = obj_player.x - x;
    var _dy = obj_player.y - y;

    if (point_distance(x, y, obj_player.x, obj_player.y) > visao)
        return;

    var _dest_x = x;
    var _dest_y = y;

    if (abs(_dx) >= abs(_dy))
    {
        _dest_x += sign(_dx) * 16;

        if (!tile_valido(_dest_x, _dest_y))
        {
            _dest_x = x;
            _dest_y += sign(_dy) * 16;
        }
    }
    else
    {
        _dest_y += sign(_dy) * 16;

        if (!tile_valido(_dest_x, _dest_y))
        {
            _dest_y = y;
            _dest_x += sign(_dx) * 16;
        }
    }

    if (tile_valido(_dest_x, _dest_y))
    {
        slime_inicio_x = x;
        slime_inicio_y = y;

        slime_destino_x = _dest_x;
        slime_destino_y = _dest_y;

        slime_timer_salto = slime_duracao_salto;
        slime_saltando = true;
    }
};