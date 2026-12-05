if (espera > 0) { espera--; exit; }

// Fechar
if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("K")))
{
	global.menu_cd = 10;
    instance_destroy();
    exit;
}

// Mover a seleção
var _dx = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")));
var _dy = (keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S"))) - (keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W")));

if (_dx != 0 || _dy != 0)
{
    var _atual    = nos[sel];
    var _melhor   = -1;
    var _melhor_d = 999999;

    for (var i = 0; i < array_length(nos); i++)
    {
        if (i == sel) continue;
        var _n   = nos[i];
        var _ddx = _n.col - _atual.col;
        var _ddy = _n.lin - _atual.lin;

        // só considera nós na direção apertada
        if (_dx != 0 && sign(_ddx) != _dx) continue;
        if (_dy != 0 && sign(_ddy) != _dy) continue;

        var _d = (_dx != 0) ? (abs(_ddx) * 10 + abs(_ddy)) : (abs(_ddy) * 10 + abs(_ddx));
        if (_d < _melhor_d) { _melhor_d = _d; _melhor = i; }
    }

    if (_melhor != -1) sel = _melhor;
}

// Comprar (Enter ou Espaço)
if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))
{
    if (motivo_bloqueio(sel) == "")
    {
        add_lv(sel);
        global.pontos--;
        with (obj_player) aplica_habilidades(true);
    }
}
