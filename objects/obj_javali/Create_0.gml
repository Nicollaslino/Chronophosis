range = 15;
dano_valor = 1;
dano = noone;

// Timer para mudar de estado
tempo_estado = game_get_speed(gamespeed_fps) * 5;
timer_estado = tempo_estado;

destino_x = 0;
destino_y = 0;
alvo = noone;
dir = 0;

// Herda as variáveis do objeto pai
event_inherited(); 

// Tabela de sprites do javali (4 direções)
sprite = 
{
    idle_right   : spr_javali_idle_right,
    idle_left    : spr_javali_idle_left,
    idle_up      : spr_javali_idle_up,
    idle_down    : spr_javali_idle_down,
    
    walk_right   : spr_javali_walk_right,
    walk_left    : spr_javali_walk_left,
    walk_up      : spr_javali_walk_up,
    walk_down    : spr_javali_walk_down,
    
    attack_right : spr_javali_attack_right,
    attack_left  : spr_javali_attack_left,
    attack_up    : spr_javali_attack_up,
    attack_down  : spr_javali_attack_down,
    
    death_right  : spr_javali_death_right,
    death_left   : spr_javali_death_left,
    death_up     : spr_javali_death_up,
    death_down   : spr_javali_death_down
};

// Função que atualiza a sprite correta de acordo com o ângulo 'dir'
atualiza_sprite_javali = function(_spr_right, _spr_left, _spr_up, _spr_down)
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
    atualiza_sprite_javali(sprite.idle_right, sprite.idle_left, sprite.idle_up, sprite.idle_down);
    image_index = 0;
    timer_estado = tempo_estado;
    image_blend = c_white;
}

estado_idle.roda = function()
{
    timer_estado--;
    var _tempo = irandom(timer_estado);
    
    if (_tempo <= tempo_estado * 0.01)
    {
        var _estado_novo = choose(estado_idle, estado_walk, estado_walk);
        troca_estado(_estado_novo);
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
    atualiza_sprite_javali(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    image_index = 0;
}

estado_walk.roda = function()
{
    timer_estado--;
    var _tempo = irandom(timer_estado);
 
    if (_tempo <= 5)
    {
        var _estado_novo = choose(estado_idle, estado_walk);
        troca_estado(_estado_novo);
    }
    
    var _x_ant = x;
    var _y_ant = y;
    
    mp_potential_step_object(destino_x, destino_y, 1, obj_colisao_presente);
    
    if (x != _x_ant || y != _y_ant)
    {
        dir = point_direction(_x_ant, _y_ant, x, y);
        atualiza_sprite_javali(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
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
    
    atualiza_sprite_javali(sprite.attack_right, sprite.attack_left, sprite.attack_up, sprite.attack_down);
    image_index = 0;
    image_speed = 1;
}    

estado_attack.roda = function()
{
    // Desloca o dano 18 pixels na frente do javali na direção do ataque
    var _dano_x = x + lengthdir_x(18, dir);
    var _dano_y = y + lengthdir_y(18, dir);

    if (dano == noone && image_index >= 2)
    {
        dano = instance_create_depth(_dano_x, _dano_y, depth, obj_dano_inimigo);
        dano.dano = dano_valor * fator_dano;
    }    
    
    if (image_index + image_speed >= image_number)
    {
        troca_estado(estado_idle);
    }
}

estado_attack.finaliza = function()
{ 
    alvo = noone;
    if (instance_exists(dano)) instance_destroy(dano);
    dano = noone;
}
#endregion

#region estado_hurt
estado_hurt.inicia = function()
{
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
    atualiza_sprite_javali(sprite.death_right, sprite.death_left, sprite.death_up, sprite.death_down);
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
        atualiza_sprite_javali(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    }
}

estado_hunt.roda = function()
{   
    if (!instance_exists(alvo))
    {
        alvo = noone;
        troca_estado(estado_idle);
        return; // Evita erro caso o jogador morra no meio da perseguição
    }
    
    var _x_ant = x;
    var _y_ant = y;
    
    mp_potential_step_object(alvo.x, alvo.y, 1.2, obj_colisao_presente);
    
    if (x != _x_ant || y != _y_ant)
    {
        dir = point_direction(_x_ant, _y_ant, x, y);
        atualiza_sprite_javali(sprite.walk_right, sprite.walk_left, sprite.walk_up, sprite.walk_down);
    }
    
    // Atacando o player usando o 'range' definido no topo
    var _dist = point_distance(x, y, alvo.x, alvo.y);
    if (_dist <= range)
    {
        troca_estado(estado_attack);
    }
    
    // Avisando aos outros javalis que o atacado precisa de ajuda
    var _n = instance_number(object_index);
    for (var i = 0; i < _n; i++)
    {
        var _javali = instance_find(object_index, i);
        if (_javali != id && _javali.alvo != alvo)
        {
            var _dist_aliado = point_distance(x, y, _javali.x, _javali.y);
            if (_dist_aliado < 80)
            {
                with (_javali)
                {
                    troca_estado(estado_hunt);
                }
            }
        }
    }
}
#endregion

// Iniciando estado com as modificações
inicia_estado(estado_idle);
