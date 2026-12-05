// Gera a caverna
var _c = caverna_monta(spr_cave, 35, 25, 160, 130, 15, 145, 11, 6);
var _fx = 792;
var _fy = 488;

var _fog_pres = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
_fog_pres.meu_tempo = "presente";

var _fog_pass = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
_fog_pass.meu_tempo = "passado";

// TESTE DAS COORDENADAS DO CHAO
for (var _jj = 0; _jj < _c.alt; _jj++)
{
    for (var _ii = 0; _ii < _c.larg; _ii++)
    {
        if (_c.passagens[_jj * _c.larg + _ii])
        {
            var _tx = (_c.x0 + _ii) * 16 + 8;
            var _ty = (_c.y0 + 3 + _jj) * 16 + 8;

            if (_ii mod 5 == 0 && _jj mod 5 == 0)
            {
               
            }
        }
    }
}
// Dados da caverna para utilização pelos inimigos
global.caverna_passagens = _c.passagens;

global.caverna_larg = _c.larg;
global.caverna_alt = _c.alt;

global.caverna_x0 = _c.x0;
global.caverna_y0 = _c.y0 + 3;

global.caverna_tile = 16;

// Mapa de células onde o slime cabe (função do script slime_ia_step)
slime_mapa_calcula();



// Inicializa o estado do puzzle dos cristais
if (!variable_global_exists("cristais_progresso"))
{
    global.cristais_progresso = 0;
}

if (!variable_global_exists("cristais_resolvido"))
{
    global.cristais_resolvido = false;
}

// Cria as colisões
caverna_colisores(_c);
show_debug_message("ENTRADA: " + string(_c.ent_x) + ", " + string(_c.ent_y));
show_debug_message("SAIDA: " + string(_c.sai_x) + ", " + string(_c.sai_y));
show_debug_message("ORIGEM: " + string(_c.x0) + ", " + string(_c.y0));
show_debug_message("TAMANHO: " + string(_c.larg) + ", " + string(_c.alt));

// Posições dos três cristais

 // Posições dos três cristais
var _cristal_x = array_create(3, -1);
var _cristal_y = array_create(3, -1);

// Procura posições para os três cristais
for (var _n = 0; _n < 3; _n++)
{
    var _melhor_x = -1;
    var _melhor_y = -1;
    var _melhor_pontuacao = -1;

    for (var _jj = 1; _jj < _c.alt - 1; _jj++)
    {
        for (var _ii = 1; _ii < _c.larg - 1; _ii++)
        {
            var _livre = true;

            // Verifica uma área 2x2 de chão
            for (var _dy = 0; _dy < 2; _dy++)
            {
                for (var _dx = 0; _dx < 2; _dx++)
                {
                    if (!_c.passagens[(_jj + _dy) * _c.larg + (_ii + _dx)])
                    {
                        _livre = false;
                    }
                }
            }

            if (!_livre) continue;

            var _px = (_c.x0 + _ii) * 16 + 8;
            var _py = (_c.y0 + 3 + _jj) * 16 + 8;

            var _pontuacao = min(
                point_distance(_px, _py, _c.ent_x, _c.ent_y),
                point_distance(_px, _py, _c.sai_x, _c.sai_y)
            );

            // Afasta os cristais uns dos outros
            for (var _k = 0; _k < _n; _k++)
            {
                _pontuacao = min(
                    _pontuacao,
                    point_distance(
                        _px, _py,
                        _cristal_x[_k],
                        _cristal_y[_k]
                    )
                );
            }

            if (_pontuacao > _melhor_pontuacao)
            {
                _melhor_pontuacao = _pontuacao;
                _melhor_x = _px;
                _melhor_y = _py;
            }
        }
    }

    // Cria o cristal na posição encontrada
    if (_melhor_x != -1)
    {
        _cristal_x[_n] = _melhor_x;
        _cristal_y[_n] = _melhor_y;

        var _cristal = instance_create_depth(
            _melhor_x,
            _melhor_y,
            -_melhor_y,
            obj_cristal_temporal
        );

        _cristal.indice = _n + 1;
        _cristal.ordem = _n + 1;

        show_debug_message("Cristal " + string(_n + 1) + " criado!");
    }
}

// =====================================
// PASSAGEM SECRETA
// =====================================

var _porta_x = -1;
var _porta_y = -1;
var _porta_pontuacao = -1;

for (var _jj = 1; _jj < _c.alt - 1; _jj++)
{
    for (var _ii = 1; _ii < _c.larg - 2; _ii++)
    {
        var _parede = true;

        // Procura três tiles de parede
        for (var _dx = 0; _dx < 3; _dx++)
        {
            if (_c.passagens[_jj * _c.larg + (_ii + _dx)])
            {
                _parede = false;
            }
        }

        if (!_parede) continue;

        var _chao_cima = true;
        var _chao_baixo = true;

        for (var _dx = 0; _dx < 3; _dx++)
        {
            if (!_c.passagens[(_jj - 1) * _c.larg + (_ii + _dx)])
                _chao_cima = false;

            if (!_c.passagens[(_jj + 1) * _c.larg + (_ii + _dx)])
                _chao_baixo = false;
        }

        if (!_chao_cima && !_chao_baixo) continue;

        var _px = (_c.x0 + _ii + 1) * 16 + 8;
        var _py = (_c.y0 + 3 + _jj) * 16 + 8;

        var _dist = min(
            point_distance(_px, _py, _c.ent_x, _c.ent_y),
            point_distance(_px, _py, _c.sai_x, _c.sai_y)
        );

        if (_dist > _porta_pontuacao)
        {
            _porta_pontuacao = _dist;
            _porta_x = _px;
            _porta_y = _py;
        }
    }
}

// Diagnóstico da posição
show_debug_message(
    "Posicao encontrada: X=" + string(_porta_x) +
    " Y=" + string(_porta_y)
);

// Cria a passagem
if (_porta_x != -1)
{
    var _passagem = instance_create_depth(
        _porta_x,
        _porta_y,
        -_porta_y,
        obj_passagem_cristais
    );

    show_debug_message("Porta secreta criada!");
}
else
{
    show_debug_message("Nenhuma parede adequada encontrada!");
}
show_debug_message("CHEGOU ANTES DOS SLIMES");

// =============================================
// SPAWN DOS SLIMES NOS DOIS PERIODOS
// =============================================

var _usados_x = array_create(12, -99999);
var _usados_y = array_create(12, -99999);

for (var _tempo = 0; _tempo < 2; _tempo++)
{
    var _camada;

    if (_tempo == 0)
        _camada = "inimigos_passado";
    else
        _camada = "inimigos_presente";

    var _usados_count = 0;

    for (var _n = 0; _n < 3; _n++)
    {
        if (_cristal_x[_n] == -1) continue;

        var _obj_slime;

        switch (_n)
        {
            case 0: _obj_slime = obj_bslime; break;
            case 1: _obj_slime = obj_pslime; break;
            case 2: _obj_slime = obj_gslime; break;
        }

        // Dois slimes para cada cristal
        for (var _q = 0; _q < 2; _q++)
        {
            var _sx = -1;
            var _sy = -1;
            var _melhor_dist = 999999;

            // Cada slime procura uma posição diferente
            var _dist_alvo = (_q == 0) ? 112 : 152;

            for (var _jj = 2; _jj < _c.alt - 2; _jj++)
            {
                for (var _ii = 2; _ii < _c.larg - 2; _ii++)
                {
                    var _livre = true;

                    // Verifica uma area 5x5 de chao
					for (var _dy = -1; _dy <= 1; _dy++)
					{
					    for (var _dx = -1; _dx <= 1; _dx++)
                        {
                           var _idx = (_jj + 1 + _dy) * _c.larg + (_ii + _dx);

							if (_idx < 0 || _idx >= array_length(_c.passagens))
							{
							    _livre = false;
							}
							else if (!_c.passagens[_idx])
							{
							    _livre = false;
							}
                        }
                    }

                    if (!_livre) continue;

                    var _tile_x = _c.x0 + _ii;
                    var _tile_y = _c.y0 + 4 + _jj;

                    var _dados_tile = tilemap_get(
                        _c.mapa,
                        _tile_x,
                        _tile_y
                    );

                    var _indice_tile = tile_get_index(_dados_tile);
                    var _tile_chao = false;

                    switch (_indice_tile)
                    {
                        case 102: case 103: case 104:
                        case 112: case 113:
                        case 115: case 116: case 117:
                        case 118: case 119: case 120:
                        case 128: case 129:
                        case 131: case 132: case 133:
                        case 144: case 145:
                        case 147: case 148:
                        case 160: case 161:
                            _tile_chao = true;
                            break;
                    }

                    if (!_tile_chao) continue;

                    var _px = _tile_x * 16 + 8;
                    var _py = _tile_y * 16 + 8;

                    var _dist = point_distance(
                        _px, _py,
                        _cristal_x[_n], _cristal_y[_n]
                    );

                    if (_dist < 80 || _dist > 176)
                        continue;

                    if (point_distance(_px, _py, _porta_x, _porta_y) < 96)
                        continue;

                    // Evita que os slimes fiquem amontoados
                    var _separado = true;

                    for (var _u = 0; _u < _usados_count; _u++)
                    {
                        if (point_distance(
                            _px, _py,
                            _usados_x[_u], _usados_y[_u]
                        ) < 48)
                        {
                            _separado = false;
                            break;
                        }
                    }

                    if (!_separado) continue;

                    var _pontuacao = abs(_dist - _dist_alvo);

                    if (_pontuacao < _melhor_dist)
                    {
                        _melhor_dist = _pontuacao;
                        _sx = _px;
                        _sy = _py;
                    }
                }
            }

            if (_sx != -1)
            {
                var _col_spawn = floor(_sx / 16) - _c.x0;
				var _lin_spawn = floor(_sy / 16) - (_c.y0 + 3);

				var _idx_spawn = _lin_spawn * _c.larg + _col_spawn;

				var _tile_spawn = tile_get_index(
					tilemap_get(_c.mapa, floor(_sx / 16), floor(_sy / 16))
				);

			   // Deslocamento vertical que corrigiu o spawn anterior

                instance_create_layer(
			    _sx - 32,
			    _sy - 32,
			    _camada,
			    _obj_slime
			    );
                _usados_x[_usados_count] = _sx;
                _usados_y[_usados_count] = _sy;
                _usados_count++;
				
            }
            else
            {
            
            }
        }
    }
}
var _esq_x = [];
var _esq_y = [];

random_set_seed(7);   // posicoes fixas (tire esta linha se quiser aleatorio a cada partida)

for (var _tentativa = 0;_tentativa < 5000 && array_length(_esq_x) < 11; _tentativa++)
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
    if (point_distance(_px, _py, _c.ent_x, _c.ent_y) < 200) continue;
    if (point_distance(_px, _py, _c.sai_x, _c.sai_y) < 160) continue;
    if (point_distance(_px, _py, 792, 488) < 200) continue;   // fogueira
    if (point_distance(_px, _py, _porta_x, _porta_y) < 96) continue;

    // separados entre si
    for (var _u = 0; _u < array_length(_esq_x); _u++)
    {
        if (point_distance(_px, _py, _esq_x[_u], _esq_y[_u]) < 120)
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

// baus nos dois tempos
baus_cria("caverna");