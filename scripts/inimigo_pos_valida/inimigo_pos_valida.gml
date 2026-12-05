// Retorna true se o inimigo pode ficar em (_px, _py).
//  - Slimes (usa_comportamento_direto): testa os 4 cantos da area de 32x32 (px+16 .. px+47).
//  - Inimigos com limita_chao_caverna = true (esqueleto): testa os "pes" da mascara
//    (metade de baixo da bbox), deslocada para (_px, _py).
//  - Qualquer outro inimigo, ou fora da caverna: sempre true.
function inimigo_pos_valida(_px, _py)
{
    if (!variable_global_exists("caverna_passagens")) return true;

    var _slime  = variable_instance_exists(id, "usa_comportamento_direto") && usa_comportamento_direto;
    var _limita = variable_instance_exists(id, "limita_chao_caverna") && limita_chao_caverna;

    if (!_slime && !_limita) return true;

    var _xs, _ys;

    if (_slime)
    {
        _xs = [_px + 16, _px + 47];
        _ys = [_py + 16, _py + 47];
    }
    else
    {
        var _dx = _px - x;
        var _dy = _py - y;
        var _b  = bbox_bottom + _dy;
        var _m  = lerp(bbox_top + _dy, _b, 0.5);

        _xs = [bbox_left + _dx, bbox_right + _dx];
        _ys = [_m, _b];
    }

    var _larg = global.caverna_larg;
    var _alt  = global.caverna_alt;

    for (var _i = 0; _i < 2; _i++)
    {
        for (var _j = 0; _j < 2; _j++)
        {
            var _c = floor(_xs[_i] / 16) - global.caverna_x0;
            var _l = floor(_ys[_j] / 16) - global.caverna_y0;

            if (_c < 0 || _c >= _larg || _l < 0 || _l >= _alt) return false;
            if (!global.caverna_passagens[_l * _larg + _c])    return false;
        }
    }

    return true;
}


// Procura o ponto de chao valido mais proximo de (_px, _py), usando o MESMO criterio do
// knockback (inimigo_pos_valida). Retorna uma struct {x, y}. Use para dropar itens.
function chao_valido_perto(_px, _py, _raio_max = 72)
{
    if (inimigo_pos_valida(_px, _py)) return { x: _px, y: _py };

    for (var _r = 8; _r <= _raio_max; _r += 8)
    {
        for (var _a = 0; _a < 360; _a += 45)
        {
            var _tx = _px + lengthdir_x(_r, _a);
            var _ty = _py + lengthdir_y(_r, _a);

            if (inimigo_pos_valida(_tx, _ty)) return { x: _tx, y: _ty };
        }
    }

    // plano B: ultima posicao valida que o inimigo pisou
    if (variable_instance_exists(id, "ult_chao_x")) return { x: ult_chao_x, y: ult_chao_y };

    return { x: _px, y: _py };
}
