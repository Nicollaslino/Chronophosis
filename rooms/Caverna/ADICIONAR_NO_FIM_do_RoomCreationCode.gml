// =============================================
// FOGUEIRA NO INICIO DA CAVERNA
// (uma versao para cada epoca; as duas compartilham a mesma chave de "usada")
// =============================================

var _fx = -1;
var _fy = -1;
var _fmelhor = 999999;

var _alvo_fx = _c.ent_x;
var _alvo_fy = _c.ent_y + 96;     // um pouco abaixo da entrada

for (var _jj = 1; _jj < _c.alt - 1; _jj++)
{
    for (var _ii = 1; _ii < _c.larg - 1; _ii++)
    {
        var _livre_f = true;

        // area 3x3 de chao
        for (var _dy = -1; _dy <= 1; _dy++)
        {
            for (var _dx = -1; _dx <= 1; _dx++)
            {
                if (!_c.passagens[(_jj + _dy) * _c.larg + (_ii + _dx)]) _livre_f = false;
            }
        }

        if (!_livre_f) continue;

        var _px = (_c.x0 + _ii) * 16 + 8;
        var _py = (_c.y0 + 3 + _jj) * 16 + 8;
        var _df = point_distance(_px, _py, _alvo_fx, _alvo_fy);

        if (_df < _fmelhor)
        {
            _fmelhor = _df;
            _fx = _px;
            _fy = _py;
        }
    }
}

if (_fx != -1)
{
    var _fog_pres = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
    _fog_pres.meu_tempo = "presente";

    var _fog_pass = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
    _fog_pass.meu_tempo = "passado";
}

// =============================================
// ESQUELETOS NOS DOIS PERIODOS
// =============================================

var _esq_x = [];
var _esq_y = [];

random_set_seed(7);   // posicoes fixas (tire esta linha se quiser aleatorio a cada partida)

for (var _tentativa = 0; _tentativa < 600 && array_length(_esq_x) < 4; _tentativa++)
{
    var _ii = irandom_range(2, _c.larg - 3);
    var _jj = irandom_range(2, _c.alt - 3);

    var _ok = true;

    // area 3x3 de chao
    for (var _dy = -1; _dy <= 1; _dy++)
    {
        for (var _dx = -1; _dx <= 1; _dx++)
        {
            if (!_c.passagens[(_jj + _dy) * _c.larg + (_ii + _dx)]) _ok = false;
        }
    }

    if (!_ok) continue;

    var _px = (_c.x0 + _ii) * 16 + 8;
    var _py = (_c.y0 + 3 + _jj) * 16 + 8;

    // longe das entradas, da fogueira e da porta secreta
    if (point_distance(_px, _py, _c.ent_x, _c.ent_y) < 240) continue;
    if (point_distance(_px, _py, _c.sai_x, _c.sai_y) < 160) continue;
    if (_fx != -1 && point_distance(_px, _py, _fx, _fy) < 200) continue;
    if (point_distance(_px, _py, _porta_x, _porta_y) < 96) continue;

    // separados entre si
    for (var _u = 0; _u < array_length(_esq_x); _u++)
    {
        if (point_distance(_px, _py, _esq_x[_u], _esq_y[_u]) < 180)
        {
            _ok = false;
            break;
        }
    }

    if (!_ok) continue;

    array_push(_esq_x, _px);
    array_push(_esq_y, _py);
}

randomize();

for (var _e = 0; _e < array_length(_esq_x); _e++)
{
    instance_create_layer(_esq_x[_e], _esq_y[_e], "inimigos_passado",  obj_esqueleto);
    instance_create_layer(_esq_x[_e], _esq_y[_e], "inimigos_presente", obj_esqueleto);
}
