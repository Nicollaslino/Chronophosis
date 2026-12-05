function caverna_cavar(_pass, _larg, _alt, _cx, _cy)
{
    for (var _linha = _cy - 1; _linha <= _cy + 1; _linha++)
    {
        for (var cl = _cx - 1; cl <= _cx + 1; cl++)
        {
            if (cl >= 0 && cl < _larg && _linha >= 0 && _linha < _alt)
            {
                _pass[_linha * _larg + cl] = true;
            }
        }
    }
}

function caverna_monta(_tileset, _x0, _y0, _larg, _alt, _col_entrada, _col_saida, _semente = 11, _espaco = 6)
{
    var _vazio = 136;
    var _cols = max(room_width div 16, _x0 + _larg + 1);
    var _lins = max(room_height div 16, _y0 + 3 + _alt + 2);

    random_set_seed(_semente);

    // Camada do presente
	var _lay = layer_create(250, "caverna_presente");
	var _mapa = layer_tilemap_create(_lay, 0, 0, _tileset, _cols, _lins);

    // 1) tudo preto
    for (var lin = 0; lin < _lins; lin++)
    {
        for (var col = 0; col < _cols; col++) tilemap_set(_mapa, _vazio, col, lin);
    }

    var _x1 = _x0 + _larg - 1;

    // 2) LABIRINTO: _pass[linha * _larg + coluna] = true onde há chão
    var _pass      = array_create(_larg * _alt, false);
    var _cols_lab  = floor((_larg - 4) / _espaco) + 1;
    var _lins_lab  = floor((_alt  - 4) / _espaco) + 1;
    var _visitados = array_create(_cols_lab * _lins_lab, false);
    var _pilha     = [];

    // começa perto da entrada
    var _inicio = clamp(round((_col_entrada - 2) / _espaco), 0, _cols_lab - 1);
    array_push(_pilha, _inicio);
    _visitados[_inicio] = true;

    // busca em profundidade: liga todos os setores
    while (array_length(_pilha) > 0)
    {
        var _atual = _pilha[array_length(_pilha) - 1];
        var _gx    = _atual mod _cols_lab;
        var _gy    = _atual div _cols_lab;
        var _cx    = 2 + _gx * _espaco;
        var _cy    = 2 + _gy * _espaco;

        caverna_cavar(_pass, _larg, _alt, _cx, _cy);

        var _opcoes = [];
        if (_gx + 1 < _cols_lab && !_visitados[_atual + 1])         array_push(_opcoes, _atual + 1);
        if (_gx > 0             && !_visitados[_atual - 1])         array_push(_opcoes, _atual - 1);
        if (_gy + 1 < _lins_lab && !_visitados[_atual + _cols_lab]) array_push(_opcoes, _atual + _cols_lab);
        if (_gy > 0             && !_visitados[_atual - _cols_lab]) array_push(_opcoes, _atual - _cols_lab);

        if (array_length(_opcoes) > 0)
        {
            var _prox = _opcoes[irandom(array_length(_opcoes) - 1)];
            var _px   = 2 + (_prox mod _cols_lab) * _espaco;
            var _py   = 2 + (_prox div _cols_lab) * _espaco;

            // escava o corredor entre os dois setores
            var _passos = max(abs(_px - _cx), abs(_py - _cy));
            for (var s = 0; s <= _passos; s++)
            {
                var _f = s / max(1, _passos);
                caverna_cavar(_pass, _larg, _alt, round(lerp(_cx, _px, _f)), round(lerp(_cy, _py, _f)));
            }

            _visitados[_prox] = true;
            array_push(_pilha, _prox);
        }
        else
        {
            array_pop(_pilha);
        }
    }

    // ligações extras (15%) para criar ciclos
    for (var gy = 0; gy < _lins_lab; gy++)
    {
        for (var gx = 0; gx < _cols_lab; gx++)
        {
            var _ax = 2 + gx * _espaco;
            var _ay = 2 + gy * _espaco;

            if (gx + 1 < _cols_lab && random(1) < 0.15)
            {
                for (var s1 = 0; s1 <= _espaco; s1++) caverna_cavar(_pass, _larg, _alt, _ax + s1, _ay);
            }
            if (gy + 1 < _lins_lab && random(1) < 0.15)
            {
                for (var s2 = 0; s2 <= _espaco; s2++) caverna_cavar(_pass, _larg, _alt, _ax, _ay + s2);
            }
        }
    }

    // liga a entrada e a saída à rede de corredores
    var _ent_x     = _col_entrada + 1;
    var _sai_x     = _col_saida + 1;
    var _ent_no    = clamp(round((_ent_x - 2) / _espaco), 0, _cols_lab - 1);
    var _sai_no    = clamp(round((_sai_x - 2) / _espaco), 0, _cols_lab - 1);
    var _ent_no_x  = 2 + _ent_no * _espaco;
    var _sai_no_x  = 2 + _sai_no * _espaco;

    for (var ln2 = 0; ln2 <= 2; ln2++)
    {
        caverna_cavar(_pass, _larg, _alt, _ent_x, ln2);
        caverna_cavar(_pass, _larg, _alt, _sai_x, ln2);
    }
    for (var c1 = min(_ent_x, _ent_no_x); c1 <= max(_ent_x, _ent_no_x); c1++) caverna_cavar(_pass, _larg, _alt, c1, 2);
    for (var c2 = min(_sai_x, _sai_no_x); c2 <= max(_sai_x, _sai_no_x); c2++) caverna_cavar(_pass, _larg, _alt, c2, 2);

    // 3) parede norte: 3 linhas (topo escuro + 2 de rocha); pontas com tiles de canto
    for (var i = _x0; i <= _x1; i++)
    {
        var _w0 = 0, _w1 = 0, _w2 = 0;
        if (i == _x0)      { _w0 = 12; _w1 = 28; _w2 = 44; }
        else if (i == _x1) { _w0 = 15; _w1 = 31; _w2 = 47; }
        else
        {
            var _k = irandom(1);                        // alterna as 2 variações do meio
            _w0 = 13 + _k;  _w1 = 29 + _k;  _w2 = 45 + _k;
        }
        tilemap_set(_mapa, _w0, i, _y0);
        tilemap_set(_mapa, _w1, i, _y0 + 1);
        tilemap_set(_mapa, _w2, i, _y0 + 2);
    }

	    // 4) Somente a entrada da caverna
	var _ent = [
	    3, 4, 5,
	    19, 20, 21,
	    35, 36, 37
	];

	for (var j = 0; j < 3; j++)
	{
	    for (var k2 = 0; k2 < 3; k2++)
	    {
	        tilemap_set(_mapa, _ent[j * 3 + k2], _x0 + _col_entrada + k2, _y0 + j);
	    }
	}

    // 5) chão: tile de borda conforme os vizinhos sem chão; detalhes só no miolo
    var _base = [144, 145, 160, 161];
    var _det = [115, 116, 117, 131, 132, 133, 147, 148, 112, 113, 128, 129];
    var _yp0  = _y0 + 3;

    for (var jj = 0; jj < _alt; jj++)
    {
        for (var ii = 0; ii < _larg; ii++)
        {
            if (!_pass[jj * _larg + ii]) continue;

            // vizinho sem chão? (fora da área conta como vazio; a parede norte, não)
            var _vn = false;
            var _vs = true;
            var _vw = true;
            var _ve = true;
            if (jj > 0)          _vn = !_pass[(jj - 1) * _larg + ii];
            if (jj < _alt - 1)   _vs = !_pass[(jj + 1) * _larg + ii];
            if (ii > 0)          _vw = !_pass[jj * _larg + ii - 1];
            if (ii < _larg - 1)  _ve = !_pass[jj * _larg + ii + 1];

            var _tile = 0;
            if (_vs)       _tile = _vw ? 118 : (_ve ? 120 : 119);     // franja de baixo
            else if (_vn)  _tile = _vw ? 102 : (_ve ? 104 : 103);     // beirada de cima
            else if (_vw)  _tile = 102;                               // beirada esquerda
            else if (_ve)  _tile = 104;                               // beirada direita
            else           _tile = (random(1) < 0.08) ? _det[irandom(array_length(_det) - 1)] : _base[irandom(3)];

            tilemap_set(_mapa, _tile, _x0 + ii, _yp0 + jj);
        }
    }

	// Cria a camada do passado com uma cópia exata do mapa
	var _lay_passado = layer_create(250, "caverna_passado");
	var _mapa_passado = layer_tilemap_create(_lay_passado, 0, 0, _tileset, _cols, _lins);

   // Copia o mapa e adiciona minerais no passado
for (var _linha_copia = 0; _linha_copia < _lins; _linha_copia++)
{
    for (var _col_copia = 0; _col_copia < _cols; _col_copia++)
    {
        var _tile_copia = tilemap_get(_mapa, _col_copia, _linha_copia);
        var _indice = tile_get_index(_tile_copia);

        // Pequena chance de encontrar minerais no chão do passado
        if (_indice == 144 || _indice == 145 ||
            _indice == 160 || _indice == 161)
        {
            if (random(1) < 0.03)
            {
                _tile_copia = tile_set_index(_tile_copia, 146);
            }
        }

        tilemap_set(_mapa_passado, _tile_copia, _col_copia, _linha_copia);
    }
}
			// Define qual época começa visível
	if (variable_global_exists("no_passado") && global.no_passado)
	{
	    layer_set_visible(_lay, false);
	    layer_set_visible(_lay_passado, true);
	}
	else
	{
	    layer_set_visible(_lay, true);
	    layer_set_visible(_lay_passado, false);
	}
    randomize();    // devolve a aleatoriedade normal ao jogo

    return {
	    mapa:      _mapa,
	    mapa_passado: _mapa_passado,
	    camada_presente: _lay,
	    camada_passado: _lay_passado,
        x0:        _x0,
        y0:        _y0,
        larg:      _larg,
        alt:       _alt,
        passagens: _pass,
        ent_x:     (_x0 + _col_entrada + 1) * 16 + 8,    // centro da abertura da entrada
        ent_y:     (_y0 + 2) * 16 + 8,
        sai_x:     (_x0 + _col_saida   + 1) * 16 + 8,    // centro da abertura da saída
        sai_y:     (_y0 + 2) * 16 + 8
    };
}
// Cria um bloco de colisão (obj_colisao_presente) cobrindo o retângulo em pixels.
function caverna_bloco(_px, _py, _w, _h)
{
    if (_w <= 0 || _h <= 0) return;

    var _i = instance_create_depth(_px, _py, 0, obj_colisao_caverna);

    var _spr = _i.sprite_index;

    _i.image_xscale = _w / sprite_get_width(_spr);
    _i.image_yscale = _h / sprite_get_height(_spr);

    _i.x = _px + sprite_get_xoffset(_spr) * _i.image_xscale;
    _i.y = _py + sprite_get_yoffset(_spr) * _i.image_yscale;

    _i.visible = false;
}

// Colisões: tudo fora da área do labirinto + as paredes do labirinto (áreas sem chão),
// com uma passagem de 32 px em cada abertura (entrada e saída).
function caverna_colisores(_c)
{
    var _t   = 16;
    var _gap = 16;                                    // meia largura da passagem
    var _xa  = _c.x0 * _t;                            // borda esquerda da área do labirinto
    var _xb  = (_c.x0 + _c.larg) * _t;                // borda direita
    var _yb  = (_c.y0 + 2) * _t;                      // última linha da parede (onde ficam as aberturas)
    var _yc  = (_c.y0 + 3) * _t;                      // início do chão
    var _yd  = (_c.y0 + 3 + _c.alt) * _t;             // fim do chão

    var _g1 = min(_c.ent_x, _c.sai_x);                // as duas passagens, da esquerda para a direita
    var _g2 = max(_c.ent_x, _c.sai_x);

    // 1) tudo acima da última linha da parede
    caverna_bloco(0, 0, room_width, _yb);

    // 2) última linha da parede, com 2 passagens
    caverna_bloco(0,           _yb, (_g1 - _gap),                 _t);
    caverna_bloco(_g1 + _gap,  _yb, (_g2 - _gap) - (_g1 + _gap),  _t);
    caverna_bloco(_g2 + _gap,  _yb, room_width - (_g2 + _gap),    _t);

	// 3) laterais e fundo da área do labirinto
	caverna_bloco(0, 0, _xa, room_height);
	caverna_bloco(_xb, 0, room_width - _xb, room_height);
	caverna_bloco(_xa, _yd, _xb - _xa, room_height - _yd);

    // 4) paredes do labirinto: células sem chão, fundidas em retângulos
    //    (corridas horizontais; uma corrida igual na linha de baixo estende o retângulo)
    
	
var _larg = _c.larg;
var _alt  = _c.alt;
var _pass = _c.passagens;

for (var _linha = 0; _linha < _alt; _linha++)
{
    var _coluna = 0;

    while (_coluna < _larg)
    {
        if (!_pass[_linha * _larg + _coluna])
        {
            var _inicio = _coluna;

            while (_coluna < _larg && !_pass[_linha * _larg + _coluna])
            {
                _coluna++;
            }

            var _largura = (_coluna - _inicio) * _t;
            var _altura = _t;

            caverna_bloco(
                (_c.x0 + _inicio) * _t,
                (_c.y0 + 3 + _linha) * _t,
                _largura,
                _altura
            );
        }
        else
        {
            _coluna++;
        }
	}
}
}
