// Herda as variáveis do objeto pai primeiro
event_inherited(); 

// Cria o caminho que o urso vai seguir
caminho = path_add();
timer_caminho = 0;

// Cria uma grade do tamanho da sala com células de 32x32 pixels
// (Dica: se tiver muitos inimigos, mova essas 3 linhas de grid para um objeto controlador)
global.grid = mp_grid_create(0, 0, room_width div 32, room_height div 32, 32, 32);
mp_grid_add_instances(global.grid, obj_colisao_presente, false);


max_vida = 10;
vida = max_vida;
poise_max = 8;
poise = poise_max;

visao = 180; // Distância em pixels para o urso notar o player
range = 30;
dano_valor = 2;
dano = noone;

tempo_estado = game_get_speed(gamespeed_fps) * 2;
timer_estado = tempo_estado;

destino_x = 0;
destino_y = 0;
alvo = noone;
dir = 0;

sprite = 
{
    idle_right   : spr_urso_idle_right,
    idle_left    : spr_urso_idle_left,
    idle_up      : spr_urso_idle_up,
    idle_down    : spr_urso_idle_down,
    
    walk_right   : spr_urso_walk_right,
    walk_left    : spr_urso_walk_left,
    walk_up      : spr_urso_walk_up,
    walk_down    : spr_urso_walk_down,
    
    attack_right : spr_urso_attack_right,
    attack_left  : spr_urso_attack_left,
    attack_up    : spr_urso_attack_up,
    attack_down  : spr_urso_attack_down,
    
    death_right  : spr_urso_death_right,
    death_left   : spr_urso_death_left,
    death_up     : spr_urso_death_up,
    death_down   : spr_urso_death_down
};
// escolher a sprite baseado na direção
atualiza_sprite_urso = function(_spr_right, _spr_left, _spr_up, _spr_down)
{
    image_xscale = 1; 

    if (dir >= 45 && dir < 135) {
        sprite_index = _spr_up;
    } else if (dir >= 135 && dir < 225) {
        sprite_index = _spr_left;
    } else if (dir >= 225 && dir < 315) {
        sprite_index = _spr_down;
    } else {
        sprite_index = _spr_right;
    }
}

estado_hunt = new estado();

#region estado_idle
estado_idle.inicia = function()
{
    atualiza_sprite_urso(sprite.idle_right, sprite.idle_left, sprite.idle_up, sprite.idle_down);
    image_index = 0;
    timer_estado = tempo_estado;
    image_blend = c_white;
}

estado_idle.roda = function()
{
    // Detecta o player automaticamente se chegar perto e estiver vivo
    if (instance_exists(obj_player) && obj_player.vida > 0)
    {
        if (point_distance(x, y, obj_player.x, obj_player.y) <= visao)
        {
            troca_estado(estado_hunt);
            return;
        }
    }

    timer_estado--;
    if (timer_estado <= 0)
    {
        troca_estado(estado_walk);
    }
}
#endregion

#region estado_walk
estado_walk.inicia = function()
{
    timer_estado = tempo_estado;
    destino_x = clamp(x + irandom_range(-150, 150), 32, room_width - 32);
    destino_y = clamp(y + irandom_range(-150, 150), 32, room_height - 32);
    
    dir = point_direction(x, y, destino_x, destino_y);
    atualiza_sprite_urso(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    image_index = 0;
}

estado_walk.roda = function()
{
    // Detecta o player enquanto patrulha
    if (instance_exists(obj_player) && obj_player.vida > 0)
    {
        if (point_distance(x, y, obj_player.x, obj_player.y) <= visao)
        {
            troca_estado(estado_hunt);
            return;
        }
    }

    timer_estado--;
    var _x_ant = x;
    var _y_ant = y;
    
    mp_potential_step_object(destino_x, destino_y, 1, obj_colisao_presente);
    
    if (x != _x_ant || y != _y_ant)
    {
        dir = point_direction(_x_ant, _y_ant, x, y);
        atualiza_sprite_urso(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    }
    
    if (point_distance(x, y, destino_x, destino_y) < 10 || timer_estado <= 0)
    {
        troca_estado(estado_idle);
    }
}
#endregion


#region estado_attack 
estado_attack.inicia = function()
{
    if (instance_exists(alvo))
    {
        dir = point_direction(x, y, alvo.x, alvo.y);
    }
    
    atualiza_sprite_urso(sprite.attack_right, sprite.attack_left, sprite.attack_up, sprite.attack_down);
    image_index = 0;
    image_speed = 1;
}


estado_attack.roda = function()
{
    var _dist_golpe = 20;
    if ((dir >= 0 && dir < 45) || (dir >= 315) || (dir >= 135 && dir < 225))
    {
        _dist_golpe = 35;
    }

    var _dano_x = x + lengthdir_x(_dist_golpe, dir);
    var _dano_y = y + lengthdir_y(_dist_golpe, dir);

    if (image_index >= 1 && image_index <= 4)
    {
        var _x = lengthdir_x(1.5, dir);
        var _y = lengthdir_y(1.5, dir);
        
        if (!place_meeting(x + _x, y, obj_colisao_presente)) x += _x;
        if (!place_meeting(x, y + _y, obj_colisao_presente)) y += _y;
        
        if (instance_exists(dano))
        {
            dano.x = _dano_x;
            dano.y = _dano_y;
        }
    }
    
    if (dano == noone && image_index >= 1)
    {
        dano = instance_create_depth(_dano_x, _dano_y, depth, obj_dano_inimigo);
        dano.dano = dano_valor * fator_dano;
        dano.image_xscale = 1.5;
        dano.image_yscale = 1.5;
    }
    
    if (image_index + image_speed >= image_number)
{
    if (instance_exists(obj_player) && obj_player.vida > 0)
    {
        troca_estado(estado_hunt);
    }
    else
    {
        troca_estado(estado_idle); 
    }
}

estado_attack.finaliza = function()
{ 
    if (instance_exists(dano)) instance_destroy(dano);
    dano = noone;
}
#endregion

estado_attack.finaliza = function()
  { 
    alvo = noone;
    if (instance_exists(dano)) instance_destroy(dano);
    dano = noone;
  }
}

#endregion

#region estado_hurt
estado_hurt.inicia = function()
{
	path_end();
    image_index = 0;
    velh = 0;
    velv = 0;
    if (instance_exists(obj_screenshake)) obj_screenshake.valor += 20;
}

estado_hurt.roda = function()
{
    if (image_index >= image_number - 0.5)
    {
        if (vida > 0) troca_estado(estado_hunt);
        else troca_estado(estado_death);
    } 
}

estado_hurt.finaliza = function()
{
    hspeed = 0;
    vspeed = 0;
    speed = 0;
    kb_x = 0;
    kb_y = 0;
    
    if (poise < 1) poise = poise_max;  
}
#endregion

#region estado_death
estado_death.inicia = function()
{
    path_end();   
    atualiza_sprite_urso(sprite.death_right, sprite.death_left, sprite.death_up, sprite.death_down);
    image_index = 0;
    image_speed = 1;
    hspeed = 0;
    vspeed = 0;
    dead = true; 
}

estado_death.roda = function()
{
    if (image_index >= image_number - 0.5)
    {
        instance_destroy();
    }
}
#endregion

#region estado_hunt
estado_hunt.inicia = function()
{
    image_index = 0;
    image_blend = c_yellow;
    
    if (instance_exists(obj_player))
    {
        alvo = obj_player.id;
        dir = point_direction(x, y, alvo.x, alvo.y);
        atualiza_sprite_urso(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    }
}

estado_hunt.roda = function()
{   
    if (!instance_exists(alvo) || alvo.vida <= 0)
    {
        path_end(); // Para o caminho atual
        alvo = noone;
        troca_estado(estado_idle);
        return; 
    }
    
    var _x_ant = x;
    var _y_ant = y;
    
    // Recalcula a rota até o jogador a cada 15 frames (0.25s) para acompanhar seus movimentos
    timer_caminho--;
    if (timer_caminho <= 0)
    {
        timer_caminho = 15;
        if (mp_grid_path(global.grid, caminho, x, y, alvo.x, alvo.y, true))
        {
            path_start(caminho, 1.8, path_action_stop, false);
        }
    }
    
    // Atualiza a sprite de acordo com a direção real em que ele está andando pelo caminho
    if (x != _x_ant || y != _y_ant)
    {
        dir = point_direction(_x_ant, _y_ant, x, y);
        atualiza_sprite_urso(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    }
    
    // Se chegou perto o suficiente, para o caminho e ataca!
    if (point_distance(x, y, alvo.x, alvo.y) <= range)
    {
        path_end();
        troca_estado(estado_attack);
    }
}

#endregion


// Inicia a máquina de estados
inicia_estado(estado_idle);


xp_valor = 48;
couro_min    = 2;
couro_max    = 3;
couro_chance = 1;
