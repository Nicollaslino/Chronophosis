// ===== PORTA NORTE: abre com o artefato ativado E no passado =====
var _passado = variable_global_exists("no_passado") && global.no_passado;
porta_aberta = ativado && _passado;

if (instance_exists(obj_player) && !menu_aberto()
    && point_in_rectangle(obj_player.x, obj_player.y, porta_x - 32, 0, porta_x + 32, porta_y + 36))
{
    if (porta_aberta) room_goto(Neve);
    else if (!ativado) mostra_msg("Porta selada: desperte o artefato.");
    else mostra_msg("A porta so abre no passado.");
}

// ===== ARTEFATO =====
if (ativado) exit;
if (!instance_exists(obj_player)) exit;

var _perto = point_distance(
    x, y,
    obj_player.x, obj_player.y
) <= 64;

if (_perto && keyboard_check_pressed(ord("F")) && !menu_aberto())
{
    if (!global.mural_lido)
    {
        show_debug_message("O artefato permanece adormecido...");
        exit;
    }

    ativado = true;

    show_debug_message("ARTEFATO TEMPORAL ATIVADO!");
}