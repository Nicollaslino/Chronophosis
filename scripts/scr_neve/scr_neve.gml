function neve_decor_def()
{
    return [
        { nome: "pino_alto",  sx:  0, sy: 48, w: 16, h: 32, cw:  8, ch: 6, n: 150 },
        { nome: "pino",       sx:  0, sy:  0, w: 16, h: 16, cw:  8, ch: 5, n:  50 },
        { nome: "dois_pinos", sx: 16, sy:  0, w: 16, h: 16, cw: 12, ch: 5, n:  30 },
        { nome: "rocha_a",    sx: 32, sy:  0, w: 16, h: 16, cw: 14, ch: 8, n:  14 },
        { nome: "rocha_b",    sx: 48, sy:  0, w: 16, h: 16, cw: 14, ch: 8, n:  14 },
        { nome: "arbusto_a",  sx:  0, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  12 },
        { nome: "arbusto_b",  sx: 16, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  12 },
        { nome: "arbusto_c",  sx: 32, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  10 },
        { nome: "arbusto_d",  sx: 48, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  10 },
        { nome: "arbusto_e",  sx: 64, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  10 },
        { nome: "arbusto_f",  sx: 80, sy: 16, w: 16, h: 16, cw:  0, ch: 0, n:  10 },
        { nome: "arbusto_g",  sx:  0, sy: 32, w: 16, h: 16, cw: 14, ch: 8, n:   8 },
        { nome: "arbusto_h",  sx: 48, sy: 32, w: 16, h: 16, cw: 14, ch: 8, n:   8 },
        { nome: "tora_a",     sx: 16, sy: 32, w: 16, h: 16, cw: 14, ch: 5, n:   6 },
        { nome: "tora_b",     sx: 64, sy: 32, w: 16, h: 16, cw: 14, ch: 5, n:   6 },
        { nome: "boneco_a",   sx: 16, sy: 64, w: 16, h: 16, cw: 10, ch: 6, n:   1 },
        { nome: "boneco_b",   sx: 32, sy: 64, w: 16, h: 16, cw: 10, ch: 6, n:   1 }
    ];
}

// Neve do chão: 70% lisa, o resto com vento
function neve_tile_chao()
{
    if (random(1) < 0.70) return 1;
    return 2 + irandom(2);
}

// Bloco de montanha de _w x _h tiles (mínimo 4 x 4): topo de neve em cima,
// miolo, e 2 linhas de rocha embaixo. Pontas usam os tiles de canto.
function neve_bloco(_mapa, _x, _y, _w, _h)
{
    var _bases = [32, 48, 64, 80];          // topo, miolo, rocha 1, rocha 2
    for (var j = 0; j < _h; j++)
    {
        var _lin = 1;
        if (j == 0)            _lin = 0;
        else if (j == _h - 2)  _lin = 2;
        else if (j == _h - 1)  _lin = 3;

        var _b = _bases[_lin];
        for (var i = 0; i < _w; i++)
        {
            var _t = 0;
            if (i == 0)            _t = _b;
            else if (i == _w - 1)  _t = _b + 3;
            else                   _t = _b + 1 + irandom(1);
            tilemap_set(_mapa, _t, _x + i, _y + j);
        }
    }
}

// true se o retângulo (em tiles) encosta numa das zonas livres [x0, y0, x1, y1]
function neve_em_livre(_zonas, _x0, _y0, _x1, _y1)
{
    for (var i = 0; i < array_length(_zonas); i++)
    {
        var _z = _zonas[i];
        if (_x0 <= _z[2] && _x1 >= _z[0] && _y0 <= _z[3] && _y1 >= _z[1]) return true;
    }
    return false;
}

// Colisor (obj_colisao_presente) cobrindo um retângulo em pixels
function neve_colisor(_px, _py, _w, _h)
{
    if (_w <= 0 || _h <= 0) return;

    var _i   = instance_create_depth(_px, _py, 0, obj_colisao_presente);
    var _spr = _i.sprite_index;
    _i.image_xscale = _w / sprite_get_width(_spr);
    _i.image_yscale = _h / sprite_get_height(_spr);
    _i.x = _px + sprite_get_xoffset(_spr) * _i.image_xscale;
    _i.y = _py + sprite_get_yoffset(_spr) * _i.image_yscale;
}
function neve_monta(_tileset, _bx, _by, _gap_s, _gap_n, _semente = 5, _n_afl = 9, _n_lagos = 8, _dens = 1)
{
    var W = room_width  div 16;
    var H = room_height div 16;
    var G = 4;                                   // largura das aberturas

    random_set_seed(_semente);

    // duas camadas: chão (neve em tudo) e relevo (montanhas, lagos) por cima
    var _map_chao = layer_tilemap_create(layer_create(95, "neve_chao"),   0, 0, _tileset, W, H);
    var _map_rel  = layer_tilemap_create(layer_create(90, "neve_relevo"), 0, 0, _tileset, W, H);

    // 1) chão de neve em toda a room
    for (var cy = 0; cy < H; cy++)
    {
        for (var cx = 0; cx < W; cx++) tilemap_set(_map_chao, neve_tile_chao(), cx, cy);
    }

    // 2) montanhas: laterais (altura total), depois norte e sul (com a abertura)
    neve_bloco(_map_rel, 0,      0, _bx, H);
    neve_bloco(_map_rel, W - _bx, 0, _bx, H);
    neve_bloco(_map_rel, 0,                0, _gap_n,                  _by);
    neve_bloco(_map_rel, _gap_n + G,       0, W - (_gap_n + G),        _by);
    neve_bloco(_map_rel, 0,          H - _by, _gap_s,                  _by);
    neve_bloco(_map_rel, _gap_s + G, H - _by, W - (_gap_s + G),        _by);

    // 3) picos extras dentro das faixas, para dar relevo (não encostam no campo nem nas aberturas)
    repeat (26)                                  // oeste
    {
        var _w = irandom_range(5, _bx - 3);
        var _h = irandom_range(5, 7);
        neve_bloco(_map_rel, irandom_range(0, _bx - 1 - _w), irandom_range(0, H - _h), _w, _h);
    }
    repeat (26)                                  // leste
    {
        var _w2 = irandom_range(5, _bx - 3);
        var _h2 = irandom_range(5, 7);
        neve_bloco(_map_rel, irandom_range(W - _bx, W - 1 - _w2), irandom_range(0, H - _h2), _w2, _h2);
    }
    repeat (30)                                  // norte
    {
        var _w3 = irandom_range(6, 10);
        var _h3 = irandom_range(5, 7);
        var _x3 = irandom_range(0, W - _w3);
        if (_x3 + _w3 > _gap_n - 1 && _x3 < _gap_n + G + 1) continue;
        neve_bloco(_map_rel, _x3, irandom_range(0, _by - _h3 - 2), _w3, _h3);
    }
    repeat (30)                                  // sul
    {
        var _w4 = irandom_range(6, 10);
        var _h4 = irandom_range(5, 7);
        var _x4 = irandom_range(0, W - _w4);
        if (_x4 + _w4 > _gap_s - 1 && _x4 < _gap_s + G + 1) continue;
        neve_bloco(_map_rel, _x4, irandom_range(H - _by + 2, H - _h4), _w4, _h4);
    }

    // 4) limpa o relevo no campo e nas aberturas (as faixas ficam só nas bordas)
    for (var fy = _by; fy < H - _by; fy++)
    {
        for (var fx = _bx; fx < W - _bx; fx++) tilemap_set(_map_rel, 0, fx, fy);
    }
    for (var ny = 0; ny < _by; ny++)
    {
        for (var nx = _gap_n; nx < _gap_n + G; nx++) tilemap_set(_map_rel, 0, nx, ny);
    }
    for (var sy2 = H - _by; sy2 < H; sy2++)
    {
        for (var sx2 = _gap_s; sx2 < _gap_s + G; sx2++) tilemap_set(_map_rel, 0, sx2, sy2);
    }

    // mapa de células bloqueadas (true = montanha ou algo já colocado)
    var _bloq = array_create(W * H, true);
    for (var by2 = _by; by2 < H - _by; by2++)
    {
        for (var bx2 = _bx; bx2 < W - _bx; bx2++) _bloq[by2 * W + bx2] = false;
    }
    for (var gy = 0; gy < _by; gy++)
    {
        for (var gx = _gap_n; gx < _gap_n + G; gx++) _bloq[gy * W + gx] = false;
    }
    for (var gy2 = H - _by; gy2 < H; gy2++)
    {
        for (var gx2 = _gap_s; gx2 < _gap_s + G; gx2++) _bloq[gy2 * W + gx2] = false;
    }

    // zonas livres na boca das duas aberturas (sem pedra, lago nem árvore)
    var _livres = [
        [_gap_s - 3, H - _by - 9, _gap_s + G + 3, H - _by],
        [_gap_n - 3, _by,         _gap_n + G + 3, _by + 9]
    ];

    // 5) montanhas soltas no campo
    var _afl  = [];
    var _tent = 0;
    while (array_length(_afl) < _n_afl && _tent < 400)
    {
        _tent++;
        var _aw = irandom_range(4, 7);
        var _ah = irandom_range(4, 6);
        var _ax = irandom_range(_bx + 3, W - _bx - 3 - _aw);
        var _ay = irandom_range(_by + 3, H - _by - 3 - _ah);

        if (neve_em_livre(_livres, _ax - 1, _ay - 1, _ax + _aw, _ay + _ah)) continue;

        var _ocupado = false;
        for (var oy = _ay - 1; oy <= _ay + _ah; oy++)
        {
            for (var ox = _ax - 1; ox <= _ax + _aw; ox++)
            {
                if (_bloq[oy * W + ox]) _ocupado = true;
            }
        }
        if (_ocupado) continue;

        neve_bloco(_map_rel, _ax, _ay, _aw, _ah);
        for (var py2 = _ay; py2 < _ay + _ah; py2++)
        {
            for (var px2 = _ax; px2 < _ax + _aw; px2++) _bloq[py2 * W + px2] = true;
        }
        array_push(_afl, [_ax, _ay, _aw, _ah]);
    }

    // 6) lagos de gelo (bloco 2x2, dá para atravessar)
    var _lagos = 0;
    _tent = 0;
    while (_lagos < _n_lagos && _tent < 400)
    {
        _tent++;
        var _lx = irandom_range(_bx + 2, W - _bx - 4);
        var _ly = irandom_range(_by + 2, H - _by - 4);

        if (neve_em_livre(_livres, _lx - 1, _ly - 1, _lx + 2, _ly + 2)) continue;

        var _lo = false;
        for (var qy = _ly - 1; qy <= _ly + 2; qy++)
        {
            for (var qx = _lx - 1; qx <= _lx + 2; qx++)
            {
                if (_bloq[qy * W + qx]) _lo = true;
            }
        }
        if (_lo) continue;

        tilemap_set(_map_rel, 5,  _lx,     _ly);
        tilemap_set(_map_rel, 6,  _lx + 1, _ly);
        tilemap_set(_map_rel, 21, _lx,     _ly + 1);
        tilemap_set(_map_rel, 22, _lx + 1, _ly + 1);
        for (var ry = _ly; ry < _ly + 2; ry++)
        {
            for (var rx = _lx; rx < _lx + 2; rx++) _bloq[ry * W + rx] = true;
        }
        _lagos++;
    }

    // 7) decoração (árvores, pedras, arbustos, toras, bonecos de neve)
    var _defs = neve_decor_def();
    for (var d = 0; d < array_length(_defs); d++)
    {
        var _df = _defs[d];
        var _qtd = round(_df.n * _dens);
        var _col = 0;
        _tent = 0;

        while (_col < _qtd && _tent < _qtd * 40)
        {
            _tent++;
            var _cx2 = irandom_range(_bx + 1, W - _bx - 2);
            var _cy2 = irandom_range(_by + 2, H - _by - 2);

            if (_bloq[_cy2 * W + _cx2]) continue;
            if (neve_em_livre(_livres, _cx2, _cy2, _cx2, _cy2)) continue;

            _bloq[_cy2 * W + _cx2] = true;

            var _px = _cx2 * 16 + 8;             // centro da célula
            var _py = _cy2 * 16 + 14;            // "pés" da decoração

            var _o = instance_create_depth(_px, _py, -_py, obj_neve_decor);
            _o.sx = _df.sx;
            _o.sy = _df.sy;
            _o.w  = _df.w;
            _o.h  = _df.h;

            if (_df.cw > 0) neve_colisor(_px - _df.cw / 2, _py - _df.ch, _df.cw, _df.ch);
            _col++;
        }
    }

    randomize();    // devolve a aleatoriedade normal ao jogo

    return {
        W: W, H: H, bx: _bx, by: _by, gap_s: _gap_s, gap_n: _gap_n, afl: _afl,
        ent_x: (_gap_s + G / 2) * 16,      // centro da abertura sul (entrada)
        ent_y: H * 16 - 24,
        sai_x: (_gap_n + G / 2) * 16,      // centro da abertura norte (saída)
        sai_y: 24
    };
}

// Colisões das montanhas (laterais, norte, sul e montanhas soltas)
function neve_colisores(_n)
{
    var _t = 16;
    var G  = 4;
    var _wpx = _n.W * _t;
    var _hpx = _n.H * _t;

    neve_colisor(0,                       0, _n.bx * _t, _hpx);                     // oeste
    neve_colisor(_wpx - _n.bx * _t,       0, _n.bx * _t, _hpx);                     // leste

    neve_colisor(0,                       0, _n.gap_n * _t,                         _n.by * _t);   // norte, esquerda
    neve_colisor((_n.gap_n + G) * _t,     0, _wpx - (_n.gap_n + G) * _t,            _n.by * _t);   // norte, direita
    neve_colisor(0,         _hpx - _n.by * _t, _n.gap_s * _t,                       _n.by * _t);   // sul, esquerda
    neve_colisor((_n.gap_s + G) * _t, _hpx - _n.by * _t, _wpx - (_n.gap_s + G) * _t, _n.by * _t);  // sul, direita

    // fechamento no fim dos corredores
    neve_colisor(_n.gap_n * _t, -_t, G * _t, _t);
    neve_colisor(_n.gap_s * _t, _hpx, G * _t, _t);

    // montanhas soltas
    for (var i = 0; i < array_length(_n.afl); i++)
    {
        var _a = _n.afl[i];
        neve_colisor(_a[0] * _t, _a[1] * _t, _a[2] * _t, _a[3] * _t);
    }
}
