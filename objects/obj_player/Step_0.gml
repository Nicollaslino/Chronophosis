global.bloqueio_cena1 = false;

if (invencivel_timer > 0)
{
    invencivel_timer--;
    image_alpha = (invencivel_timer % 4 < 2) ? 0.5 : 1;
}
else
{
    image_alpha = 1;
}

// Morte do jogador
if (vida <= 0 && estado_atual != estado_death)
{
    morrendo = true;
    troca_estado(estado_death);
}
// Não permitir ações durante a morte
// Bloqueia controles durante hit e morte
if (estado_atual == estado_hit || morrendo)
{
    up = false;
    down = false;
    left = false;
    right = false;
    attack = false;
}
// Procura se o obj_fim existe na fase
if (instance_exists(obj_fim)) {
    var distancia = distance_to_object(obj_fim);
    if (distancia < 10) {
        room_goto(Floresta);
    }
}

//Inputs
var _livre = !menu_aberto();
up     = _livre && (keyboard_check(vk_up)    || keyboard_check(ord("W")));
down   = _livre && (keyboard_check(vk_down)  || keyboard_check(ord("S")));
right  = _livre && (keyboard_check(vk_right) || keyboard_check(ord("D")));
left   = _livre && (keyboard_check(vk_left)  || keyboard_check(ord("A")));
attack = _livre && (keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("J")));

//Recarga da cura
if (global.cura_cd > 0) global.cura_cd--;

if (_livre && keyboard_check_pressed(ord("Q")) && global.h_cura > 0
    && global.cura_cd <= 0 && vida > 0 && vida < max_vida)
{
    vida = min(max_vida, vida + global.h_cura);               // 1 de vida por nível (troque por "* 2" se quiser mais forte)
    global.cura_cd = game_get_speed(gamespeed_fps) * 70;      // 70 s = 1:10
}
if (_livre && vida > 0 && global.menu_cd <= 0)
{
    if (keyboard_check_pressed(ord("K")))      instance_create_depth(0, 0, -10001, obj_skills);
    else if (keyboard_check_pressed(ord("I"))) instance_create_depth(0, 0, -10001, obj_inventario);
}
if (_livre && vida > 0)
{
    if (keyboard_check_pressed(ord("Z"))) usar_pocao();
    if (keyboard_check_pressed(ord("1"))) lanca_magia("fogo");
    if (keyboard_check_pressed(ord("2"))) lanca_magia("gelo");
}

// Knockback do jogador
if (kb_x != 0 || kb_y != 0)
{
    var _novo_x = x + kb_x;
    var _novo_y = y + kb_y;

    if (!place_meeting(_novo_x, y, obj_colisao_pai)
    && player_area_valida(_novo_x, y))
        x = _novo_x;
    else
        kb_x = 0;

    if (!place_meeting(x, _novo_y, obj_colisao_pai)
    && player_area_valida(x, _novo_y))
        y = _novo_y;
    else
        kb_y = 0;

    kb_x *= 0.70;
    kb_y *= 0.70;

    if (abs(kb_x) < 0.1) kb_x = 0;
    if (abs(kb_y) < 0.1) kb_y = 0;
}
// Rodar máquina de estados
roda_estado();

show_debug_message("X: " + string(x) + " | Y: " + string(y));

// Movimento normal
if (!morrendo)
{
    move_and_collide(velh, velv, obj_colisao_pai);
}

global.bloqueio_cena1 = false;

depth = -y;
if (global.levelup_timer > 0) global.levelup_timer--;


if (global.msg_timer > 0) global.msg_timer--;
if (global.magia_cd  > 0) global.magia_cd--;
if (global.menu_cd   > 0) global.menu_cd--;
global.mana = min(global.mana_max, global.mana + 3 / game_get_speed(gamespeed_fps));   // 3 de mana por segundo

// ===== FINAL DO JOGO =====
if (!variable_instance_exists(id, "fim_timer")) { fim_timer = 0; viu_golem = false; golems_vivos = 0; }

if (room == Neve)
{
    golems_vivos = 0;
    with (obj_golem) if (vida > 0) other.golems_vivos++;
    if (golems_vivos > 0) viu_golem = true;

    if (viu_golem && golems_vivos == 0 && vida > 0)
    {
        fim_timer++;
        invencivel_timer = 30;

        var _fps = game_get_speed(gamespeed_fps);
        if (fim_timer > _fps * 15 || (fim_timer > _fps * 6 && keyboard_check_pressed(vk_enter)))
        {
            apaga_save();
            global.cristais_progresso = 0;
            global.cristais_resolvido = false;
            global.mural_lido = false;
            global.alavanca_ancestral_ativada = false;
            room_goto(Rm_Menu);
        }
    }
}

// ===== MUSICA DE CADA CENARIO =====
var _musica = -1;
if (room == Cena1 || room == Floresta) _musica = mus_floresta;
else if (room == Caverna)              _musica = mus_caverna;
else if (room == Neve)                 _musica = mus_montanha;

if (_musica == -1)
{
    audio_stop_all();                       // camara: silencio
}
else if (!audio_is_playing(_musica))
{
    audio_stop_all();
    audio_play_sound(_musica, 1, true, 0.5); // 0.5 = volume
}