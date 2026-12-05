if (global.tempo_cd > 0) global.tempo_cd--;

if (global.aviso_tempo_timer > 0)
{
    global.aviso_tempo_timer--;
}

// Faz o flash branco/azul desaparecer suavemente
if (global.flash_tempo_alpha > 0)
{
    global.flash_tempo_alpha = lerp(global.flash_tempo_alpha, 0, 0.12);
    if (global.flash_tempo_alpha < 0.01) global.flash_tempo_alpha = 0;
}
global.dbg_bloqueado = false;
global.dbg_culpado   = noone;
global.dbg_jog       = noone;

if (instance_exists(obj_player) && variable_global_exists("col_passado"))
{
    var _lista = global.no_passado ? global.col_presente : global.col_passado;

    with (obj_player)
    {
        var _l = bbox_left   - 4;
        var _t = bbox_top    - 4;
        var _r = bbox_right  + 4;
        var _b = bbox_bottom + 4;
        global.dbg_jog = [_l, _t, _r, _b];

        for (var _k = 0; _k < array_length(_lista); _k++)
        {
            var _c = _lista[_k];
            var _cruza_x = (_l <= _c[2]) && (_r >= _c[0]);
            var _cruza_y = (_t <= _c[3]) && (_b >= _c[1]);

            if (_cruza_x && _cruza_y)
            {
                global.dbg_bloqueado = true;
                global.dbg_culpado   = _c;
                break;
            }
        }
    }
}

if (room == Neve)
{
    global.no_passado = true;
    if (keyboard_check_pressed(ord("E")) && !menu_aberto()) mostra_msg("O tempo esta travado aqui!");
    exit;
}

// A viagem só roda quando a tecla E for pressionada!
if (keyboard_check_pressed(ord("E")) && !menu_aberto() && global.tempo_cd <= 0)
{
    var _vai_para_passado = !global.no_passado;
    var _tempo_destino    = _vai_para_passado ? "passado" : "presente";
    var _tempo_atual      = global.no_passado ? "passado" : "presente";
    var _pode_viajar      = true;

    // 1. Acorda todas as camadas de colisão
    var _lay_col_pass = layer_get_id("colisoes_passado");
    var _lay_inst_2   = layer_get_id("Instances_2");
    var _lay_dec_pass = layer_get_id("decoracao_passado");

    if (layer_exists(_lay_col_pass)) instance_activate_layer(_lay_col_pass);
    if (layer_exists(_lay_inst_2))   instance_activate_layer(_lay_inst_2);
    if (layer_exists(_lay_dec_pass)) instance_activate_layer(_lay_dec_pass);

    instance_activate_object(obj_colisao_pai);
    instance_activate_object(obj_colisao_passado);
    instance_activate_object(obj_colisao_presente);
    instance_activate_object(obj_decoracao_pai);
	instance_activate_object(obj_colisao_caverna);

    // Filtra decorações temporariamente para o destino
    with (obj_decoracao_pai)
    {
        if (!variable_instance_exists(id, "meu_tempo"))
        {
            meu_tempo = (layer == _lay_dec_pass || layer == _lay_inst_2) ? "passado" : "presente";
        }
        if (meu_tempo != _tempo_destino) instance_deactivate_object(id);
    }

     if (global.dbg_bloqueado) _pode_viajar = false;

    // Se o player detectou bloqueio na Cena1, impede a viagem ANTES de filtrar as colisões!
    if (variable_global_exists("bloqueio_cena1") && global.bloqueio_cena1)
    {
        _pode_viajar = false;
    }

    // 3. Define qual época vai ficar ativa (destino se livre, atual se bloqueado)
    var _tempo_final = _pode_viajar ? _tempo_destino : _tempo_atual;

    // Aplica filtro final nas colisões
    if (_tempo_final == "passado") instance_deactivate_object(obj_colisao_presente);
    else instance_deactivate_object(obj_colisao_passado);

    // Aplica filtro final nas decorações
    instance_activate_object(obj_decoracao_pai);
    with (obj_decoracao_pai)
    {
        if (meu_tempo != _tempo_final) instance_deactivate_object(id);
        else visible = true;
    }

    // 4. Se foi bloqueado, mostra o aviso e encerra aqui
    if (!_pode_viajar)
    {
    global.aviso_tempo_timer = game_get_speed(gamespeed_fps) * 2;
    exit;
    }


    // 5. CAMINHO LIVRE! Confirma a viagem, dispara o flash e troca o cenário
    global.no_passado = _vai_para_passado;
	global.tempo_cd = max(180, 480 - global.h_cooldown * 60);   // 8 s, menos 1 s por nível (mínimo 3 s)
    global.aviso_tempo_timer = 0;
    global.flash_tempo_alpha = 0.85;
    // audio_play_sound(snd_viagem_tempo, 1, false);

    // Troca Grupos (Cena1)
    if (layer_exists(layer_get_id("Grupo_Presente"))) layer_set_visible("Grupo_Presente", !global.no_passado);
    if (layer_exists(layer_get_id("Grupo_Passado")))  layer_set_visible("Grupo_Passado", global.no_passado);

    // Troca Camadas soltas (Cena2)
   var _camadas_presente = ["base", "ponte", "Assets_1", "chao", "agua", "fundo", "efeitos_agua", "caverna_presente"];
   var _camadas_passado = ["base_passado", "chao_passado", "agua_passado", "fundo_passado", "efeitos_agua_passado", "caverna_passado"];	
	
    for (var i = 0; i < array_length(_camadas_presente); i++)
    {
        var _id_pres = layer_get_id(_camadas_presente[i]);
        if (layer_exists(_id_pres)) layer_set_visible(_id_pres, !global.no_passado);
    }

    for (var i = 0; i < array_length(_camadas_passado); i++)
    {
        var _id_pass = layer_get_id(_camadas_passado[i]);
        if (layer_exists(_id_pass)) layer_set_visible(_id_pass, global.no_passado);
    }

    // 6. Alterna INIMIGOS
    instance_activate_object(obj_inimigo_pai);
	with (obj_inimigo_pai)
	{
	    visible = (meu_tempo == _tempo_final);

	    if (meu_tempo != _tempo_final)
	    {
	        instance_deactivate_object(id);
	    }
	}
}