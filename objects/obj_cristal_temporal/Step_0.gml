// ---- AVISO ao chegar perto (uma vez, com intervalo para nao repetir) ----
if (dica_cd > 0) dica_cd--;
var _perto_dica = instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= 64;
if (_perto_dica && !perto_antes && dica_cd <= 0 && !menu_aberto() && !global.cristais_resolvido)
{
    dica_cd = game_get_speed(gamespeed_fps) * 8;
    if (global.no_passado) mostra_msg("Anote os numeros dos cristais. Aperte [E] para voltar ao presente e use [F] neles nessa ordem.");
    else                   mostra_msg("Aperte [F] nos cristais em ordem (1, 2, 3). Veja os numeros no passado ([E]).");
}
perto_antes = _perto_dica;

// Só permite interação no presente
if (global.no_passado) exit;

// Puzzle já resolvido
if (global.cristais_resolvido) exit;

// Cristal já ativado
if (ativado) exit;

// Verifica se o jogador existe
if (!instance_exists(obj_player)) exit;

// Verifica proximidade
var _perto = point_distance(x, y, obj_player.x, obj_player.y) <= 64;

if (_perto && keyboard_check_pressed(ord("F")) && !menu_aberto())
{
    // Verifica se a ordem está correta
    if (ordem == global.cristais_progresso + 1)
    {
        ativado = true;
        global.cristais_progresso++;

        show_debug_message("Cristal correto!");

        // Verifica se os três foram ativados
        if (global.cristais_progresso >= 3)
        {
            global.cristais_resolvido = true;
            mostra_msg("Cristais ativados! Va ao PASSADO ([E]) e entre na porta da caverna.");
            show_debug_message("PUZZLE DOS CRISTAIS RESOLVIDO!");
        }
    }
    else
    {
        // Sequência errada: reinicia
        global.cristais_progresso = 0;
        mostra_msg("Ordem errada! Os cristais se apagaram. Confira os numeros no passado.");

        with (obj_cristal_temporal)
        {
            ativado = false;
        }

        show_debug_message("Sequencia incorreta! Tente novamente.");
    }
}