var _perto = instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < alcance;
if (_perto && !instance_exists(obj_dialogo) && keyboard_check_pressed(ord("F")))
{
    var _d = instance_create_depth(0, 0, -10000, obj_dialogo);
    _d.linhas = falas;
    _d.nome   = nome;
}