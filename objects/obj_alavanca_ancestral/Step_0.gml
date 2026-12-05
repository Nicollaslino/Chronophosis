// A alavanca só existe no passado
if (!global.no_passado)
{
    visible = false;
    exit;
}

visible = true;

if (!instance_exists(obj_player)) exit;
if (global.alavanca_ancestral_ativada) exit;

var _perto = point_distance(x, y, obj_player.x, obj_player.y) <= 32;

if (_perto && keyboard_check_pressed(ord("F")) && !menu_aberto())
{
    global.alavanca_ancestral_ativada = true;
    ativada = true;
}