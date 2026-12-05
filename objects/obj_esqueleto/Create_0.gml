// Atributos que o pai (obj_inimigo_pai) le no Create: precisam existir ANTES do event_inherited
max_vida  = 3;
vida      = max_vida;
poise_max = 6;

event_inherited();


visao            = 320;    // distancia para notar o jogador
range            = 34;     // abaixo disso: ataque corpo a corpo
alcance_tiro     = 260;    // ate onde ele atira (bem maior que o corpo a corpo)
dist_preferida   = 150;    // ao ter visada e estar mais perto que isso, ele para de avancar
dano_valor       = 1 ;      // dano do golpe corpo a corpo
dano_flecha      = 1.0;
vel_flecha       = 5;
alcance_flecha   = 340;
tempo_recarga    = 110;    // frames entre tiros
duracao_tiro     = 46;     // frames da animacao de tiro
frame_disparo    = 28;     // frame (de duracao_tiro) em que a flecha sai
duracao_ataque   = 30;     // frames da animacao de golpe
frame_golpe      = 12;     // frame em que o golpe acerta
vel_andar        = 0.6;
vel_perseguir    = 1.0;

xp_valor         = 40;
couro_chance     = 0;      // esqueleto nao dropa couro

drop_flechas_chance = 0.85;
drop_flechas_min    = 2;
drop_flechas_max    = 5;

// ----------------------------------------------------------------------------
dano = noone;
alvo = noone;
dir  = 0;
recarga = irandom(40);
t_estado = 0;
disparou = false;
dropou_flechas = false;
timer_morte = -1;

tempo_estado  = game_get_speed(gamespeed_fps) * 2;
timer_estado  = tempo_estado;
destino_x = x;
destino_y = y;

limita_chao_caverna = true;   // usa inimigo_pos_valida (nao sai do chao da caverna)
ult_chao_x = x;
ult_chao_y = y;

// ----------------------------------------------------------------------------
// SPRITES (de lado, virados para a direita). Origem ajustada para os pes.
// ----------------------------------------------------------------------------
var _lista = [spr_skeleton_idle, spr_skeleton_walk, spr_skeleton_attack_sword, spr_skeleton_hurt, spr_skeleton_death];
for (var i = 0; i < array_length(_lista); i++)
{
    sprite_set_offset(_lista[i], 44, sprite_get_height(_lista[i]));
}
sprite_set_bbox_mode(spr_skeleton_idle, bboxmode_manual);
sprite_set_bbox(spr_skeleton_idle, 34, 36, 54, 63);
sprite_index = -1;
mask_index   = spr_skeleton_idle;

anim   = "idle";
anim_t = 0;
prog   = 0;
lado   = 1;

atualiza_sprite_esqueleto = function(_acao)
{
    if (anim != _acao) { anim = _acao; anim_t = 0; prog = 0; }

    var _h = lengthdir_x(1, dir);
    if (_h > 0.15)       lado = 1;
    else if (_h < -0.15) lado = -1;
}

anima_por_tempo = function(_t, _dur)
{
    prog = clamp(_t / _dur, 0, 0.999);
}

// ----------------------------------------------------------------------------
// FUNCOES AUXILIARES
// ----------------------------------------------------------------------------
percebe_player = function()
{
    return instance_exists(obj_player) && obj_player.vida > 0
        && point_distance(x, y, obj_player.x, obj_player.y) <= visao;
}

tem_visada = function()
{
    if (!instance_exists(alvo)) return false;
    return collision_line(x, y - 8, alvo.x, alvo.y - 8, obj_colisao_pai, false, true) == noone;
}

// Anda respeitando paredes e o chao da caverna. Retorna true se saiu do lugar.
move_esqueleto = function(_dir, _vel)
{
    var _vx = lengthdir_x(_vel, _dir);
    var _vy = lengthdir_y(_vel, _dir);
    var _preso = place_meeting(x, y, obj_colisao_pai);
    var _moveu = false;

    if ((_preso || !place_meeting(x + _vx, y, obj_colisao_pai)) && inimigo_pos_valida(x + _vx, y))
    {
        x += _vx;
        _moveu = true;
    }

    if ((_preso || !place_meeting(x, y + _vy, obj_colisao_pai)) && inimigo_pos_valida(x, y + _vy))
    {
        y += _vy;
        _moveu = true;
    }

    return _moveu;
}

// Direcao para chegar ao jogador: reta se ha visada; senao segue o campo de
// distancias da caverna (o mesmo dos slimes) para contornar paredes.
direcao_ate_alvo = function()
{
    var _reta = point_direction(x, y, alvo.x, alvo.y);

    if (tem_visada()) return _reta;
    if (!variable_global_exists("slime_mapa") || !slime_campo_atualiza()) return _reta;

    var _larg = global.caverna_larg;
    var _alt  = global.caverna_alt;
    var _c = floor(x / 16) - global.caverna_x0;
    var _l = floor(y / 16) - global.caverna_y0;

    if (_c < 0 || _c >= _larg || _l < 0 || _l >= _alt) return _reta;

    var _d_atual = global.slime_campo[_l * _larg + _c];
    if (_d_atual == 9999) return _reta;

    var _dxs = [1, -1, 0, 0];
    var _dys = [0, 0, 1, -1];
    var _melhor = -1;
    var _melhor_d = _d_atual;

    for (var _k = 0; _k < 4; _k++)
    {
        var _nc = _c + _dxs[_k];
        var _nl = _l + _dys[_k];

        if (_nc < 0 || _nc >= _larg || _nl < 0 || _nl >= _alt) continue;

        var _nd = global.slime_campo[_nl * _larg + _nc];

        if (_nd < _melhor_d)
        {
            _melhor_d = _nd;
            _melhor = _k;
        }
    }

    if (_melhor == -1) return _reta;

    var _tx = (global.caverna_x0 + _c + _dxs[_melhor]) * 16 + 8;
    var _ty = (global.caverna_y0 + _l + _dys[_melhor]) * 16 + 8;

    return point_direction(x, y, _tx, _ty);
}

// ----------------------------------------------------------------------------
// ESTADOS
// ----------------------------------------------------------------------------
estado_hunt   = new estado();
estado_shoot  = new estado();

#region estado_idle
estado_idle.inicia = function()
{
    atualiza_sprite_esqueleto("idle");
    image_index = 0;
    image_speed = 1;
    timer_estado = tempo_estado;
}

estado_idle.roda = function()
{
    if (percebe_player())
    {
        troca_estado(estado_hunt);
        return;
    }

    timer_estado--;
    if (timer_estado <= 0) troca_estado(estado_walk);
}
#endregion

#region estado_walk
estado_walk.inicia = function()
{
    timer_estado = tempo_estado;
    destino_x = clamp(x + irandom_range(-120, 120), 32, room_width - 32);
    destino_y = clamp(y + irandom_range(-120, 120), 32, room_height - 32);

    dir = point_direction(x, y, destino_x, destino_y);
    atualiza_sprite_esqueleto("walk");
    image_index = 0;
    image_speed = 1;
}

estado_walk.roda = function()
{
    if (percebe_player())
    {
        troca_estado(estado_hunt);
        return;
    }

    timer_estado--;

    var _dir_passo = point_direction(x, y, destino_x, destino_y);
    var _moveu = move_esqueleto(_dir_passo, vel_andar);

    if (_moveu)
    {
        dir = _dir_passo;
        atualiza_sprite_esqueleto("walk");
    }

    if (!_moveu || point_distance(x, y, destino_x, destino_y) < 8 || timer_estado <= 0)
    {
        troca_estado(estado_idle);
    }
}
#endregion

#region estado_hunt
estado_hunt.inicia = function()
{
    image_index = 0;
    image_speed = 1;

    if (instance_exists(obj_player))
    {
        alvo = obj_player.id;
        dir = point_direction(x, y, alvo.x, alvo.y);
        atualiza_sprite_esqueleto("walk");
    }
}

estado_hunt.roda = function()
{
    if (!instance_exists(alvo) || alvo.vida <= 0)
    {
        alvo = noone;
        troca_estado(estado_idle);
        return;
    }

    var _dist = point_distance(x, y, alvo.x, alvo.y);

    // Perdeu o jogador de vista
    if (_dist > visao * 1.6)
    {
        alvo = noone;
        troca_estado(estado_idle);
        return;
    }

    var _px = (alvo.bbox_left + alvo.bbox_right) / 2;
    var _py = (alvo.bbox_top + alvo.bbox_bottom) / 2;
    var _dx = _px - x;
    var _dy = _py - (y - 14);

    // Frente a frente e perto: golpe de espada
    if (abs(_dx) <= range && abs(_dy) <= 18)
    {
        dir = (_dx < 0) ? 180 : 0;
        troca_estado(estado_attack);
        return;
    }

    // Perto mas desalinhado: anda ate ficar de frente
    if (point_distance(x, y - 14, _px, _py) <= 64)
    {
        var _lado_alvo = (_dx < 0) ? 1 : -1;
        var _dm = point_direction(x, y, _px + _lado_alvo * 24, _py + 14);
        if (move_esqueleto(_dm, vel_perseguir))
        {
            dir = (_dx < 0) ? 180 : 0;
            atualiza_sprite_esqueleto("walk");
        }
        return;
    }

    var _visada = tem_visada();

    // De longe: atira
    if (_dist <= alcance_tiro && _visada && recarga <= 0)
    {
        troca_estado(estado_shoot);
        return;
    }

    // Aproxima, a menos que ja esteja na distancia preferida com visada
    if (!_visada || _dist > dist_preferida)
    {
        var _d = direcao_ate_alvo();

        if (move_esqueleto(_d, vel_perseguir))
        {
            dir = _d;
            atualiza_sprite_esqueleto("walk");
        }
    }
    else
    {
        // parado, mirando
        dir = point_direction(x, y, alvo.x, alvo.y);
        atualiza_sprite_esqueleto("idle");
    }
}
#endregion

#region estado_shoot (ataque a distancia)
estado_shoot.inicia = function()
{
    t_estado = 0;
    disparou = false;

    if (instance_exists(alvo)) dir = point_direction(x, y, alvo.x, alvo.y);

    atualiza_sprite_esqueleto("shoot");
    image_index = 0;
}

estado_shoot.roda = function()
{
    t_estado++;

    // Mira ate o momento do disparo
    if (!disparou && instance_exists(alvo))
    {
        dir = point_direction(x, y, alvo.x, alvo.y);
        atualiza_sprite_esqueleto("shoot");
    }

    anima_por_tempo(t_estado, duracao_tiro);

    if (!disparou && t_estado >= frame_disparo)
    {
        disparou = true;
        recarga = tempo_recarga;

        var _ang = dir;
        if (instance_exists(alvo)) _ang = point_direction(x, y - 16,
            (alvo.bbox_left + alvo.bbox_right) / 2, (alvo.bbox_top + alvo.bbox_bottom) / 2);

        var _f = instance_create_depth(x + lengthdir_x(16, _ang), y - 16 + lengthdir_y(16, _ang), depth, obj_flecha_inimigo);
        _f.angulo  = _ang;
        _f.dano    = dano_flecha * fator_dano;
        _f.vel     = vel_flecha;
        _f.alcance = alcance_flecha;
    }

    if (t_estado >= duracao_tiro)
    {
        if (instance_exists(obj_player) && obj_player.vida > 0) troca_estado(estado_hunt);
        else troca_estado(estado_idle);
    }
}

estado_shoot.finaliza = function()
{
    image_speed = 1;
}
#endregion

#region estado_attack (corpo a corpo)
estado_attack.inicia = function()
{
    t_estado = 0;

    if (instance_exists(alvo)) dir = point_direction(x, y, alvo.x, alvo.y);

    atualiza_sprite_esqueleto("attack");
    image_index = 0;
}

estado_attack.roda = function()
{
    t_estado++;
    anima_por_tempo(t_estado, duracao_ataque);

    var _dano_x = x + lengthdir_x(20, dir);
    var _dano_y = y - 14 + lengthdir_y(20, dir);

    if (dano == noone && t_estado >= frame_golpe)
    {
        dano = instance_create_depth(_dano_x, _dano_y, depth, obj_dano_inimigo);
        dano.dano = dano_valor * fator_dano;
    }
    else if (instance_exists(dano))
    {
        dano.x = _dano_x;
        dano.y = _dano_y;
    }

    if (t_estado >= duracao_ataque)
    {
        if (instance_exists(obj_player) && obj_player.vida > 0) troca_estado(estado_hunt);
        else troca_estado(estado_idle);
    }
}

estado_attack.finaliza = function()
{
    image_speed = 1;
    if (instance_exists(dano)) instance_destroy(dano);
    dano = noone;
}
#endregion

#region estado_hurt
estado_hurt.inicia = function()
{
    t_estado = 0;
    atualiza_sprite_esqueleto("hurt");
    if (instance_exists(obj_screenshake)) obj_screenshake.valor += 8;
}

estado_hurt.roda = function()
{
    t_estado++;

    if (t_estado >= 16)
    {
        if (vida > 0) troca_estado(estado_hunt);
        else troca_estado(estado_death);
    }
}

estado_hurt.finaliza = function()
{
    kb_x = 0;
    kb_y = 0;
    if (instance_exists(dano)) instance_destroy(dano);
    dano = noone;
    if (poise < 1) poise = poise_max;
}
#endregion

#region estado_death (o pai chama inicia() uma unica vez ao zerar a vida)
estado_death.inicia = function()
{
    atualiza_sprite_esqueleto("death");
    image_index = 0;
    image_speed = 1;
    dead = true;

    // Se nao houver sprite de morte, some depois de um tempo
    timer_morte = 150;

    // Drop de flechas, SEMPRE em chao valido (mesmo criterio do knockback do slime)
    if (!dropou_flechas)
    {
        dropou_flechas = true;

        if (random(1) < drop_flechas_chance)
        {
            var _p = chao_valido_perto(x, y);
            var _d = instance_create_depth(_p.x, _p.y, -_p.y, obj_item_mundo);
            _d.item_id = "flecha";
            _d.qtd     = irandom_range(drop_flechas_min, drop_flechas_max);
        }
    }
}
#endregion

inicia_estado(estado_idle);
