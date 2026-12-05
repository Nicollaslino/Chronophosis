// Cria baus em lugares que o jogador consegue alcancar a pe
function bau_bloqueado(_x, _y, _era)
{
    var _l = _x - 10, _t = _y - 14, _r = _x + 10, _b = _y + 4;
    if (collision_rectangle(_l, _t, _r, _b, obj_colisao_caverna, false, true) != noone) return true;
    if (collision_rectangle(_l, _t, _r, _b, obj_colisao_porta,   false, true) != noone) return true;
    var _obj = (_era == "passado") ? obj_colisao_passado : obj_colisao_presente;
    return collision_rectangle(_l, _t, _r, _b, _obj, false, true) != noone;
}

// espalha pelo mapa a partir do jogador e devolve os pontos alcancaveis
function bau_pontos(_era, _raio)
{
    var _p = instance_find(obj_player, 0);
    var _sx = _p.x, _sy = _p.y;
    var _fila = [[_sx, _sy]];
    var _visto = {};
    var _bons = [];
    var _dirs = [[16, 0], [-16, 0], [0, 16], [0, -16]];
    _visto[$ "0_0"] = true;

    for (var i = 0; i < array_length(_fila); i++)
    {
        var _c = _fila[i];
        if (point_distance(_sx, _sy, _c[0], _c[1]) > 96) array_push(_bons, _c);

        for (var d = 0; d < 4; d++)
        {
            var _nx = _c[0] + _dirs[d][0];
            var _ny = _c[1] + _dirs[d][1];
            var _k = string(round((_nx - _sx) / 16)) + "_" + string(round((_ny - _sy) / 16));

            if (variable_struct_exists(_visto, _k)) continue;
            _visto[$ _k] = true;

            if (_nx < 32 || _ny < 32 || _nx > room_width - 32 || _ny > room_height - 32) continue;
            if (point_distance(_sx, _sy, _nx, _ny) > _raio) continue;
            if (bau_bloqueado(_nx, _ny, _era)) continue;

            array_push(_fila, [_nx, _ny]);
        }
    }
    return _bons;
}

// _loot: um item da lista para cada bau
function bau_espalha(_era, _lista_era, _loot, _raio)
{
    var _pontos = bau_pontos(_era, _raio);
    var _usados = [];
    var _n = 0;

    for (var t = 0; t < 2000 && _n < array_length(_loot) && array_length(_pontos) > 0; t++)
    {
        var _c = _pontos[irandom(array_length(_pontos) - 1)];
        var _ok = true;

        for (var u = 0; u < array_length(_usados); u++)
        {
            if (point_distance(_c[0], _c[1], _usados[u][0], _usados[u][1]) < 140) _ok = false;
        }
        if (!_ok) continue;

        array_push(_usados, _c);
        instance_create_depth(_c[0], _c[1], -_c[1], obj_bau,
            { loot: _loot[_n], meu_tempo: _lista_era, num: _n });
        _n++;
    }
    show_debug_message("Baus criados (" + _lista_era + "): " + string(_n));
}

function baus_cria(_local)
{
    random_set_seed(31);   // mesmos lugares a cada partida

    if (_local == "floresta")
    {
        bau_espalha("presente", "presente", ["sorte", "sorte", "sorte"], 700);
        bau_espalha("passado",  "passado",  ["sorte", "sorte", "sorte"], 700);
    }
    else if (_local == "caverna")
    {
        bau_espalha("presente", "presente", ["sorte", "sorte", "sorte"], 1200);
        bau_espalha("passado",  "passado",  ["sorte", "sorte", "sorte"], 1200);
    }
    else if (_local == "neve")
    {
        bau_espalha("presente", "ambos", ["suprimento", "suprimento", "suprimento", "suprimento"], 800);
    }

    randomize();
}
