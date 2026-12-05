if (interagido) exit;
if (!instance_exists(obj_player)) exit;

var _perto = point_distance(x, y, obj_player.x, obj_player.y) <= 55;

if (_perto && keyboard_check_pressed(ord("F")) && !menu_aberto())
{
    interagido = true;
	global.mural_lido = true;
    show_debug_message("As inscricoes revelam um segredo...");
	
}