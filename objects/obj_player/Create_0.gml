if (!variable_global_exists("nivel") || (variable_global_exists("rpg_reiniciar") && global.rpg_reiniciar))
{
    global.nivel      = 1;
    global.xp         = 0;
    global.xp_prox    = 30;   // XP necessário para o próximo nível
    global.pontos     = 0;    // pontos de habilidade para gastar

    global.h_ataque   = 0;    // nível de cada habilidade
    global.h_vida     = 0;
    global.h_resist   = 0;
    global.h_cura     = 0;
    global.h_cooldown = 0;
	global.h_fogo     = 0;
    global.h_gelo     = 0;
    global.h_queima   = 0;   // nó Queimadura   (0 ou 1)
	global.h_resfria = 0;   // nó Resfriamento (0 ou 1)
    global.h_congela  = 0;   // nó Congelamento (0 ou 1)

    global.cura_cd      = 0;  // recarga da cura (frames)
    global.tempo_cd     = 0;  // recarga da viagem no tempo (frames)
    global.levelup_timer = 0; // mostra o aviso "NIVEL X!"
	global.menu_cd = 0;       // evita reabrir um menu no mesmo frame em que ele fecha
    inv_init();
	aplica_save();   // se o menu pediu "Continuar", restaura o progresso salvo


    global.rpg_reiniciar = false;
}

invencivel_timer = 0; // Tempo de proteção após levar um golpe
max_vida = 5;
vida = max_vida;

poise_max = +5
poise = poise_max;

meu_dano = noone;
dano_ataque = 1;
dano_poise = 6;imageindex = 0;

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

player_area_valida = function(_px, _py)
{
    // Área central do jogador (ajustável ao tamanho da máscara)
    var _esq = _px + 8;
    var _dir = _px + 24;
    var _topo = _py + 8;
    var _baixo = _py + 24;

    var _col_ini = floor(_esq / 16);
    var _col_fim = floor((_dir - 1) / 16);

    var _lin_ini = floor(_topo / 16);
    var _lin_fim = floor((_baixo - 1) / 16);

    for (var _lin = _lin_ini; _lin <= _lin_fim; _lin++)
    {
        for (var _col = _col_ini; _col <= _col_fim; _col++)
        {
            var _cx = _col * 16 + 8;
            var _cy = _lin * 16 + 8;

            if (!tile_valido(_cx, _cy))
                return false;
        }
    }

    return true;
};

//Iniciar estado idle
estado_idle = new estado();

//Iniciar estado walk
estado_walk = new estado();

//Iniciar estado walk
estado_walk = new estado();

//Iniciar estado attack
estado_attack = new estado();

estado_hit    = new estado();

estado_death = new estado();


lida_dano = function(_dano = 1, _poise = 1, _origem_x = x, _origem_y = y)
{
	
    if (menu_aberto()) return;
    if (invencivel_timer > 0 || vida <= 0) return;

    invencivel_timer = 60;

    vida -= _dano * (1 - global.h_resist * 0.1) * (1 - reducao_armadura());
    vida = max(vida, 0);

    poise = max(poise - _poise, 0);

    if (vida <= 0)
    {
        morrendo = true;
        troca_estado(estado_death);
        return;
    }

    var _dir_kb = point_direction(_origem_x, _origem_y, x, y);

    kb_x = lengthdir_x(2, _dir_kb);
    kb_y = lengthdir_y(2, _dir_kb);

    troca_estado(estado_hit);
};

#region estado_idle

estado_idle.inicia = function()
{
	
	var _sprite = define_sprite(dir, spr_player_idle_side, spr_player_idle_front, spr_player_idle_back);
	
	sprite_index = _sprite;
	
	//Animação começa do 1º frame
	image_index = 0;
}

estado_idle.roda = function()
{
	// Garante que o espelhamento do idle na ultima direção olhada
	if (dir == 2) {
		image_xscale = -1;
	} else {
		image_xscale = 1;
	}

	if (up xor down or left xor right)
	{
		troca_estado(estado_walk);
	}
	
	
    if (attack)
    {
        velh = 0; // Força a parada imediata
        velv = 0;
        troca_estado(estado_attack);
    }
	
	if (keyboard_check_released(ord("H")))
	{
		troca_estado(estado_hit);
	}
}

#endregion

#region estado_walk
estado_walk.inicia = function()
{
    // Primeiro calcula as velocidades baseadas nas teclas
    velv = (down - up) * velocidade;
    velh = (right - left) * velocidade;

    // Depois calcula a direção correta
    if (velh != 0 || velv != 0) {
        dir = (point_direction(0, 0, velh, velv) div 90);
    }
  
    sprite_index = define_sprite(dir, spr_player_walk_side, spr_player_walk_front, spr_player_walk_back);
    image_index  = 0;
}

estado_walk.roda = function()
{
     //Atualiza as velocidades
     velv = (down - up) * velocidade;
     velh = (right - left) * velocidade;
     
     //Se o jogador está se movendo, atualiza a direção
     if (velh != 0 || velv != 0)
     {
          dir = (point_direction(0, 0, velh, velv) div 90); 
     }
     
     // Aplica o espelhamento correto baseado na direção (0 = Direita, 2 = Esquerda)
     if (dir == 2) 
     {
          image_xscale = -1; // Inverte para a esquerda
     } 
     else 
     {
          image_xscale = 1;  // Normal para Direita, Cima e Baixo
     }
     
     // Define o sprite
     sprite_index = define_sprite(dir, spr_player_walk_side, spr_player_walk_front, spr_player_walk_back);
	
     // Se parou de mover, volta para o IDLE
     if (velh == 0 && velv == 0)
     {
         troca_estado(estado_idle); 
     }
	 
	 //Indo para o estado de ataque
     if (attack)
    {
       velh = 0; // Evita que ele deslize um frame para frente
       velv = 0;
       troca_estado(estado_attack);
    }

}
 
#endregion

#region estado_attack
estado_attack.inicia = function()
{
    velh = 0;
    velv = 0;

    sprite_index = define_sprite(dir, spr_player_attack_side, spr_player_attack_front, spr_player_attack_back);
    image_index = 0;
    image_speed = 1;

    var _angulo = dir * 90;

    // ARCO: com flechas, atira (usa a mesma animação de ataque, por enquanto)
    if (global.arma == "arco" && inv_count("flecha") > 0)
    {
        inv_remove("flecha", 1);
        var _f = instance_create_depth(x + lengthdir_x(16, _angulo), y + lengthdir_y(16, _angulo), depth, obj_flecha);
        _f.angulo = _angulo;
        _f.dano   = dano_ataque * 0.6;
        meu_dano  = noone;
        return;
    }
    if (global.arma == "arco") mostra_msg("Sem flechas! Ataque corpo a corpo.");

    // ESPADA (padrão)
    var _x = x + lengthdir_x(20, _angulo);
    var _y = y + lengthdir_y(20, _angulo);

    meu_dano = instance_create_depth(_x, _y, depth, obj_dano_player);
    meu_dano.dano_poise = dano_poise;
    meu_dano.dano       = dano_ataque;
    meu_dano.image_angle = _angulo;
}

estado_attack.roda = function()
{
   // Garante o fim do ataque assim que passar do último frame
   if (image_index + image_speed >= image_number)
   {
	   troca_estado(estado_idle);   
   }
}
estado_attack.finaliza = function()
{
    if (instance_exists(meu_dano)) instance_destroy(meu_dano);
}

#endregion

estado_hit.inicia = function()
{
    velh = 0;
    velv = 0;

    sprite_index = define_sprite(
        dir,
        spr_player_hit_side,
        spr_player_hit_front,
        spr_player_hit_back
    );

    image_index = 0;
    image_speed = 1;

    image_xscale = (dir == 2) ? -1 : 1;

    timer_hit = 15;

    if (instance_exists(obj_screenshake))
        obj_screenshake.valor += 20;
};

estado_hit.roda = function()
{
    timer_hit--;

    if (image_index + image_speed >= image_number || timer_hit <= 0)
    {
        troca_estado(estado_idle);
    }
};

estado_death.inicia = function()
{
    sprite_index = spr_player_death;
    image_index = 0;
    image_speed = 1;
    velh = 0; // Garante que ele não deslize morto
    velv = 0;
}

estado_death.roda = function()
{
    if (image_index + image_speed >= image_number)
    {
        image_index = image_number - 1;
        image_speed = 0;

        if (!instance_exists(obj_gameover)) instance_create_depth(0, 0, -10002, obj_gameover);
    }
}


//Iniciar variáveis
#region iniciando as variáveis

//Controles
up = noone;
down = noone;
left = noone;
right = noone;
attack = noone;

//Variáveis de movimento
//Começa parado
velh = 0;
velv = 0;

//Velocidade do jogador
velocidade = 3;

//Controlar a direção em que o jogador está olhando
dir = 0;

//aplica os efeitos da habilidades
aplica_habilidades = function(_acabou_de_comprar = false)
{
    var _max_antigo = max_vida;

    max_vida    = 5 + global.h_vida;                // cada nível = +1 coração
    dano_ataque = 1 + global.h_ataque * 0.5;        // cada nível = +0,5 de dano

    // o coração novo vem cheio
    if (_acabou_de_comprar && max_vida > _max_antigo) vida += (max_vida - _max_antigo);

    vida = min(vida, max_vida);
}
aplica_habilidades();
// Combate e invulnerabilidade
invencivel_timer = 0;
recebeu_dano = false;
morrendo = false;

// Knockback recebido
kb_x = 0;
kb_y = 0;
vida = max_vida;   // entra na fase com a vida cheia (igual a antes)




#endregion
//Inicia máquina de estado
inicia_estado(estado_idle);

if (global.checkpoint_room == room)
{
    x = global.checkpoint_x;
    y = global.checkpoint_y;
}

if (variable_global_exists("entrada_room") && global.entrada_room == room)
{
    x = global.entrada_x;
    y = global.entrada_y;
    global.entrada_room = -1;     // vale só uma vez
}

// Evita jogador duplicado: o novo (da room) assume o lugar do antigo,
// herdando a vida se o antigo ainda estava vivo.
with (obj_player)
{
    if (id != other.id)
    {
        if (vida > 0) other.vida = vida;
        instance_destroy();
    }
}