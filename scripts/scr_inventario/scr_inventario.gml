function inv_init()
{
    global.inv_max   = 12;      // número de espaços
    global.inv       = [];      // lista de { id, qtd }
    global.arma      = "espada";
    global.armadura  = "";
    global.mana_max  = 60;
    global.mana      = global.mana_max
    global.magia_cd = game_get_speed(gamespeed_fps) * 3;      // 3 s entre magias
    global.msg_texto = "";
    global.msg_timer = 0;
	global.usados         = [];   // fogueiras acesas e baús abertos (para não repetir após morrer)
    global.checkpoint_room = -1;  // room do último ponto de retorno
    global.checkpoint_x    = 0;
    global.checkpoint_y    = 0;
	global.entrada_room = -1;
    global.entrada_x    = 0;
    global.entrada_y    = 0;


    // Catálogo de itens. Para criar item novo, é só copiar uma linha.
    global.catalogo = {
        arco:       { nome: "Arco",              curto: "Arco",       tipo: "arma",     empilha: false, max_pilha: 1,  cor: c_orange, desc: "Dano de 60% do ataque, mas alcance longo. Gasta 1 flecha por tiro." },
        flecha:     { nome: "Flecha",            curto: "Flecha",     tipo: "municao",  empilha: true,  max_pilha: 30, cor: c_olive,  desc: "Municao do arco." },
        arm_couro:  { nome: "Armadura de Couro", curto: "Arm. Couro", tipo: "armadura", empilha: false, max_pilha: 1,  cor: c_maroon, desc: "Reduz em 10% o dano recebido.", reducao: 0.10 },
        arm_ferro:  { nome: "Armadura de Ferro", curto: "Arm. Ferro", tipo: "armadura", empilha: false, max_pilha: 1,  cor: c_silver, desc: "Reduz em 20% o dano recebido.", reducao: 0.20 },
        pocao:      { nome: "Pocao de Cura",     curto: "Pocao",      tipo: "pocao",    empilha: true,  max_pilha: 9,  cor: c_red,    desc: "Recupera 3 de vida. Atalho: tecla Z.", cura: 3 },
        livro_fogo: { nome: "Grimorio de Fogo",  curto: "Fogo",       tipo: "magia",    empilha: false, max_pilha: 1,  cor: c_orange, desc: "Tecla 1: bola de fogo (40 mana). Evolua na arvore de habilidades (K).", mana: 40, tecla: "1" },
        livro_gelo: { nome: "Grimorio de Gelo",  curto: "Gelo",       tipo: "magia",    empilha: false, max_pilha: 1,  cor: c_aqua,   desc: "Tecla 2: raio de gelo (30 mana). Evolua na arvore de habilidades (K).", mana: 30, tecla: "2" },
		couro:      { nome: "Couro",            curto: "Couro",      tipo: "material", empilha: true,  max_pilha: 20, cor: make_color_rgb(150, 100, 60), desc: "Pele de animal. Junte 5 e use para fazer uma Armadura de Couro." }
    };

    // Começa o jogo já com os grimórios de fogo e gelo
    // (num "Continuar", aplica_save() troca global.inv pelo inventário salvo)
    array_push(global.inv, { id: "livro_fogo", qtd: 1 });
    array_push(global.inv, { id: "livro_gelo", qtd: 1 });
}

function item_info(_id)
{
    if (variable_struct_exists(global.catalogo, _id)) return global.catalogo[$ _id];
    return undefined;
}

// Devolve quantos foram realmente guardados (0 = inventário cheio)
function inv_add(_id, _qtd = 1)
{
    var _info = item_info(_id);
    if (is_undefined(_info)) return 0;

    var _resto = _qtd;

    // 1) completa pilhas que já existem
    if (_info.empilha)
    {
        for (var i = 0; i < array_length(global.inv); i++)
        {
            var _s = global.inv[i];
            if (_s.id == _id && _s.qtd < _info.max_pilha)
            {
                var _cabe = min(_resto, _info.max_pilha - _s.qtd);
                _s.qtd += _cabe;
                _resto -= _cabe;
                if (_resto <= 0) return _qtd;
            }
        }
    }

    // 2) abre espaços novos
    while (_resto > 0 && array_length(global.inv) < global.inv_max)
    {
        var _n = _info.empilha ? min(_resto, _info.max_pilha) : 1;
        array_push(global.inv, { id: _id, qtd: _n });
        _resto -= _n;
    }

    return _qtd - _resto;
}

function inv_count(_id)
{
    var _total = 0;
    for (var i = 0; i < array_length(global.inv); i++)
    {
        if (global.inv[i].id == _id) _total += global.inv[i].qtd;
    }
    return _total;
}

function inv_remove(_id, _qtd = 1)
{
    var _resto = _qtd;
    for (var i = array_length(global.inv) - 1; i >= 0 && _resto > 0; i--)
    {
        var _s = global.inv[i];
        if (_s.id != _id) continue;

        var _tira = min(_resto, _s.qtd);
        _s.qtd -= _tira;
        _resto -= _tira;
        if (_s.qtd <= 0) array_delete(global.inv, i, 1);
    }
    return _qtd - _resto;
}

function mostra_msg(_txt)
{
    global.msg_texto = _txt;
    global.msg_timer = game_get_speed(gamespeed_fps) * 2;
}

function reducao_armadura()
{
    if (global.armadura == "") return 0;
    return item_info(global.armadura).reducao;
}

function menu_aberto()
{
    return instance_exists(obj_dialogo) || instance_exists(obj_skills)
        || instance_exists(obj_inventario) || instance_exists(obj_gameover);
}

function usar_pocao()
{
    if (!instance_exists(obj_player)) return false;

    if (inv_count("pocao") <= 0)
    {
        mostra_msg("Sem pocoes!");
        return false;
    }

    var _p = obj_player;
    if (_p.vida <= 0 || _p.vida >= _p.max_vida)
    {
        mostra_msg("A vida ja esta cheia.");
        return false;
    }

    _p.vida = min(_p.max_vida, _p.vida + item_info("pocao").cura);
    inv_remove("pocao", 1);
    mostra_msg("Pocao usada!");
    return true;
}

function lanca_magia(_tipo)
{
    if (!instance_exists(obj_player)) return false;

    var _livro = (_tipo == "fogo") ? "livro_fogo" : "livro_gelo";
    if (inv_count(_livro) <= 0) return false;      // não tem a magia: não faz nada
    if (global.magia_cd > 0)    return false;

    var _custo = item_info(_livro).mana;
    if (global.mana < _custo)
    {
        mostra_msg("Mana insuficiente!");
        return false;
    }

    global.mana    -= _custo;
    global.magia_cd = game_get_speed(gamespeed_fps) * 0.5;   // 0,5 s entre magias

    var _p   = obj_player;
    var _ang = _p.dir * 90;
    var _m   = instance_create_depth(_p.x + lengthdir_x(16, _ang), _p.y + lengthdir_y(16, _ang), -10000, obj_magia);
    _m.tipo   = _tipo;
    _m.angulo = _ang;

    if (_tipo == "fogo")
    {
        _m.nivel  = global.h_fogo;                                   // só aumenta o dano
        _m.efeito = global.h_queima;                                 // 1 = nó "Queimadura" comprado
        _m.dano   = _p.dano_ataque * (1.5 + 0.25 * global.h_fogo);   // +0,25x por nível
    }
    else
    {
        _m.nivel   = global.h_gelo;       // tempo do resfriamento
        _m.resfria = global.h_resfria;    // 1 = nó Resfriamento comprado
        _m.efeito  = global.h_congela;    // 1 = nó Congelamento comprado
        _m.dano    = _p.dano_ataque * 0.8;
    }
    return true;
}


// Usa/equipa o item do espaço _i (chamada pela tela do inventário)
function inv_usar(_i)
{
    if (_i < 0 || _i >= array_length(global.inv)) return;

    var _s    = global.inv[_i];
    var _info = item_info(_s.id);

    switch (_info.tipo)
    {
        case "pocao":
            usar_pocao();
            break;

        case "arma":
            if (global.arma == _s.id) { global.arma = "espada"; mostra_msg("Espada equipada."); }
            else                      { global.arma = _s.id;    mostra_msg(_info.nome + " equipado."); }
            break;

        case "armadura":
            if (global.armadura == _s.id) { global.armadura = ""; mostra_msg(_info.nome + " removida."); }
            else                          { global.armadura = _s.id; mostra_msg(_info.nome + " equipada."); }
            break;

        case "municao":
            mostra_msg("Municao do arco. Equipe o arco para usar.");
            break;

        case "magia":
            mostra_msg("Magia: aperte a tecla [" + _info.tecla + "].");
            break;
			
		case "material":
            if (_s.id == "couro")
            {
                if (inv_count("arm_couro") > 0)
                {
                    mostra_msg("Voce ja tem a Armadura de Couro.");
                }
                else if (inv_count("couro") < 5)
                {
                    mostra_msg("Precisa de 5 couros (voce tem " + string(inv_count("couro")) + ").");
                }
                else if (inv_add("arm_couro") > 0)
                {
                    inv_remove("couro", 5);
                    mostra_msg("Armadura de Couro criada!");
                }
                else
                {
                    mostra_msg("Inventario cheio!");
                }
			}
            break;
    }
}
	
function usado_existe(_chave)
{
    // seguro: se o jogador ainda não criou os globais, nada foi usado
    if (!variable_global_exists("usados")) return false;

    for (var i = 0; i < array_length(global.usados); i++)
    {
        if (global.usados[i] == _chave) return true;
    }
    return false;
}

function usado_marca(_chave)
{
    if (!variable_global_exists("usados")) global.usados = [];
    if (!usado_existe(_chave)) array_push(global.usados, _chave);
}

// Sorteia o conteúdo de um baú: devolve uma lista de [id, quantidade].
// Itens únicos (arco, armadura de ferro, grimórios) não saem se você já tem.
function sorteia_bau(_rolagens = 2)
{
    //        id            peso  min  max  único?
    var _pool = [
        ["pocao",       30, 1,  2, false],
        ["flecha",      30, 5, 10, false],
        ["arco",        10, 1,  1, true],
        ["arm_ferro",    8, 1,  1, true]
    ];
    var _res = [];

    repeat (_rolagens)
    {
        // candidatos válidos nesta rolagem
        var _cand = [];
        var _soma = 0;

        for (var i = 0; i < array_length(_pool); i++)
        {
            var _p = _pool[i];

            if (_p[4] && inv_count(_p[0]) > 0) continue;   // único que já tem

            var _ja = false;
            for (var j = 0; j < array_length(_res); j++)
            {
                if (_res[j][0] == _p[0]) _ja = true;       // já saiu neste baú
            }
            if (_ja) continue;

            array_push(_cand, _p);
            _soma += _p[1];
        }

        if (_soma <= 0) break;

        // sorteio por peso
        var _sorteio = random(_soma);
        for (var i = 0; i < array_length(_cand); i++)
        {
            _sorteio -= _cand[i][1];
            if (_sorteio <= 0)
            {
                array_push(_res, [_cand[i][0], irandom_range(_cand[i][2], _cand[i][3])]);
                break;
            }
        }
    }
  return _res; 
}

function jogador_perto(_x, _y, _raio = 56)
{
    return instance_exists(obj_player) && obj_player.vida > 0
        && point_distance(_x, _y - 8, obj_player.x, obj_player.y) < _raio;
}
function lista_globais_save()
{
    // globais simples que entram no save (as que não existirem viram 0)
    return ["nivel", "xp", "xp_prox", "pontos",
            "h_ataque", "h_vida", "h_resist", "h_cura", "h_cooldown",
            "h_fogo", "h_gelo", "h_queima", "h_congela", "h_resfria",
            "arma", "armadura"];
}

function tem_save()
{
    return file_exists("save.json");
}

function apaga_save()
{
    if (file_exists("save.json")) file_delete("save.json");
}

// Grava o jogo. Chamada pela fogueira, depois de definir o checkpoint.
function salva_jogo()
{
    var _d = {
        versao: 1,
        sala:   room_get_name(global.checkpoint_room),
        x:      global.checkpoint_x,
        y:      global.checkpoint_y,
        inv:    global.inv,
        usados: global.usados
    };

    var _nomes = lista_globais_save();
    for (var i = 0; i < array_length(_nomes); i++)
    {
        _d[$ _nomes[i]] = variable_global_exists(_nomes[i]) ? variable_global_get(_nomes[i]) : 0;
    }

    var _f = file_text_open_write("save.json");
    file_text_write_string(_f, json_stringify(_d));
    file_text_close(_f);
}

// Lê o arquivo e devolve a estrutura (ou undefined se não existir / estiver corrompido)
function carrega_save()
{
    if (!file_exists("save.json")) return undefined;

    var _f   = file_text_open_read("save.json");
    var _txt = file_text_read_string(_f);
    file_text_close(_f);

    try
    {
        var _s = json_parse(_txt);
        if (is_struct(_s) && variable_struct_exists(_s, "sala")) return _s;
    }
    catch (_erro)
    {
    }
    return undefined;
}

function aplica_save()
{
    if (!variable_global_exists("save_pendente")) return;
    if (!is_struct(global.save_pendente)) return;

    var _s     = global.save_pendente;
    var _nomes = lista_globais_save();

    for (var i = 0; i < array_length(_nomes); i++)
    {
        if (variable_struct_exists(_s, _nomes[i])) variable_global_set(_nomes[i], _s[$ _nomes[i]]);
    }

    global.inv    = _s.inv;
    global.usados = _s.usados;

    global.checkpoint_room = asset_get_index(_s.sala);
    global.checkpoint_x    = _s.x;
    global.checkpoint_y    = _s.y;

    global.save_pendente = undefined;
}
// 0 = janela, 1 = sem bordas (tela cheia sem moldura)
function carrega_modo_tela()
{
    ini_open("config.ini");
    var _m = ini_read_real("video", "modo", 0);
    ini_close();
    return _m;
}

function aplica_modo_tela(_modo, _salvar = false)
{
    if (_modo == 1)
    {
        window_enable_borderless_fullscreen(true);
        window_set_fullscreen(true);
    }
    else
    {
        window_set_fullscreen(false);
        window_enable_borderless_fullscreen(false);
        window_set_showborder(true);
    }

    if (_salvar)
    {
        ini_open("config.ini");
        ini_write_real("video", "modo", _modo);
        ini_close();
    }
}


// ---- Desenho de icones (global: usado pelo inventario E pelos itens caidos no mundo) ----
function desenha_poligono(_x, _y, _s, _pts, _cor_fill, _cor_borda)
{
    var _n = array_length(_pts) div 2;

    draw_set_color(_cor_fill);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex(_x, _y);
    for (var i = 0; i < _n; i++) draw_vertex(_x + _pts[i * 2] * _s, _y + _pts[i * 2 + 1] * _s);
    draw_vertex(_x + _pts[0] * _s, _y + _pts[1] * _s);
    draw_primitive_end();

    draw_set_color(_cor_borda);
    draw_primitive_begin(pr_linestrip);
    for (var j = 0; j < _n; j++) draw_vertex(_x + _pts[j * 2] * _s, _y + _pts[j * 2 + 1] * _s);
    draw_vertex(_x + _pts[0] * _s, _y + _pts[1] * _s);
    draw_primitive_end();
}

function desenha_icone_item(_id, _x, _y, _s = 1)
{
    var _info   = item_info(_id);
    var _cor    = is_undefined(_info) ? c_gray : _info.cor;
    var _escuro = merge_color(_cor, c_black, 0.45);
    var _claro  = merge_color(_cor, c_white, 0.45);

    // variáveis auxiliares (declaradas aqui para valerem em todos os "case")
    var _ang = 0, _ux = 0, _uy = 0, _px = 0, _py = 0;
    var _tx = 0, _ty = 0, _bx = 0, _by = 0;

    draw_set_alpha(1);

    switch (_id)
    {
        // ---------------- POÇÃO: frasco vermelho com rolha ----------------
        case "pocao":
            draw_set_color(make_color_rgb(200, 225, 240));                     // gargalo
            draw_rectangle(_x - 4 * _s, _y - 15 * _s, _x + 4 * _s, _y - 4 * _s, false);
            draw_set_color(make_color_rgb(140, 95, 55));                       // rolha
            draw_rectangle(_x - 5 * _s, _y - 19 * _s, _x + 5 * _s, _y - 15 * _s, false);
            draw_set_color(make_color_rgb(215, 40, 55));                       // líquido
            draw_circle(_x, _y + 5 * _s, 12 * _s, false);
            draw_set_color(c_white);                                           // brilho
            draw_set_alpha(0.55);
            draw_circle(_x - 4 * _s, _y + 1 * _s, 3 * _s, false);
            draw_set_alpha(1);
            draw_set_color(make_color_rgb(235, 245, 255));                     // contorno
            draw_circle(_x, _y + 5 * _s, 12 * _s, true);
            draw_rectangle(_x - 4 * _s, _y - 15 * _s, _x + 4 * _s, _y - 4 * _s, true);
        break;

        // ---------------- FLECHA: haste, ponta e penas na diagonal ----------------
        case "flecha":
            _ang = 45;
            _ux = lengthdir_x(1, _ang);  _uy = lengthdir_y(1, _ang);           // direção da flecha
            _px = lengthdir_x(1, _ang + 90);  _py = lengthdir_y(1, _ang + 90); // perpendicular
            _tx = _x + _ux * 17 * _s;  _ty = _y + _uy * 17 * _s;               // ponta
            _bx = _x - _ux * 17 * _s;  _by = _y - _uy * 17 * _s;               // cauda

            draw_set_color(make_color_rgb(150, 100, 55));                      // haste
            draw_line_width(_bx, _by, _tx, _ty, 3 * _s);

            draw_set_color(make_color_rgb(205, 210, 220));                     // ponta de metal
            draw_triangle(_tx, _ty,
                          _tx - _ux * 9 * _s + _px * 5 * _s, _ty - _uy * 9 * _s + _py * 5 * _s,
                          _tx - _ux * 9 * _s - _px * 5 * _s, _ty - _uy * 9 * _s - _py * 5 * _s, false);

            draw_set_color(make_color_rgb(215, 55, 55));                       // penas
            for (var f = 0; f < 2; f++)
            {
                var _sx = _bx + _ux * (2 + f * 5) * _s;
                var _sy = _by + _uy * (2 + f * 5) * _s;
                draw_line_width(_sx, _sy, _sx - _ux * 5 * _s + _px * 5 * _s, _sy - _uy * 5 * _s + _py * 5 * _s, 2 * _s);
                draw_line_width(_sx, _sy, _sx - _ux * 5 * _s - _px * 5 * _s, _sy - _uy * 5 * _s - _py * 5 * _s, 2 * _s);
            }
        break;

        // ---------------- ARCO: curva de madeira com corda ----------------
        case "arco":
            var _ccx = _x + 10 * _s;
            var _rad = 22 * _s;
            var _a0x = _ccx + lengthdir_x(_rad, 120);
            var _a0y = _y   + lengthdir_y(_rad, 120);

            draw_set_color(make_color_rgb(150, 95, 40));
            var _ult_x = _a0x;
            var _ult_y = _a0y;
            for (var g = 130; g <= 240; g += 10)
            {
                var _gx = _ccx + lengthdir_x(_rad, g);
                var _gy = _y   + lengthdir_y(_rad, g);
                draw_line_width(_ult_x, _ult_y, _gx, _gy, 4 * _s);
                _ult_x = _gx;
                _ult_y = _gy;
            }
            draw_set_color(make_color_rgb(225, 225, 215));                     // corda
            draw_line_width(_a0x, _a0y, _ult_x, _ult_y, 1.5 * _s);
        break;

        // ---------------- ARMADURAS (couro e ferro): peitoral na cor do item ----------------
        case "arm_couro":
        case "arm_ferro":
            desenha_poligono(_x, _y, _s,
                [-18, -12,  -9, -17,  -5, -12,  5, -12,  9, -17,  18, -12,
                  14,  -2,  10,   0,  10,  16, -10, 16, -10,   0, -14,  -2],
                _cor, _escuro);

            draw_set_color(_escuro);                                           // costura central e cinto
            draw_line_width(_x, _y - 11 * _s, _x, _y + 15 * _s, 1.5 * _s);
            draw_rectangle(_x - 10 * _s, _y + 6 * _s, _x + 10 * _s, _y + 10 * _s, false);

            draw_set_color(_claro);
            if (_id == "arm_ferro")
            {
                draw_circle(_x - 6 * _s, _y - 6 * _s, 1.5 * _s, false);        // rebites
                draw_circle(_x + 6 * _s, _y - 6 * _s, 1.5 * _s, false);
                draw_circle(_x - 6 * _s, _y + 1 * _s, 1.5 * _s, false);
                draw_circle(_x + 6 * _s, _y + 1 * _s, 1.5 * _s, false);
            }
            else
            {
                for (var p = 0; p < 4; p++)                                    // pontos de costura
                {
                    draw_circle(_x - 4 * _s, _y - 8 * _s + p * 4 * _s, 1 * _s, false);
                    draw_circle(_x + 4 * _s, _y - 8 * _s + p * 4 * _s, 1 * _s, false);
                }
            }
        break;

        // ---------------- GRIMÓRIOS: livro com chama ou floco de neve ----------------
        case "livro_fogo":
        case "livro_gelo":
            var _fogo = (_id == "livro_fogo");
            var _capa = _fogo ? make_color_rgb(125, 28, 22) : make_color_rgb(22, 65, 130);

            draw_set_color(make_color_rgb(235, 225, 195));                     // páginas
            draw_rectangle(_x - 11 * _s, _y - 17 * _s, _x + 16 * _s, _y + 17 * _s, false);
            draw_set_color(_capa);                                             // capa
            draw_rectangle(_x - 14 * _s, _y - 18 * _s, _x + 13 * _s, _y + 18 * _s, false);
            draw_set_color(merge_color(_capa, c_black, 0.4));                  // lombada
            draw_rectangle(_x - 14 * _s, _y - 18 * _s, _x - 9 * _s, _y + 18 * _s, false);
            draw_set_color(c_black);
            draw_rectangle(_x - 14 * _s, _y - 18 * _s, _x + 13 * _s, _y + 18 * _s, true);

            if (_fogo)
            {
                draw_set_color(make_color_rgb(255, 150, 30));                  // chama
                draw_triangle(_x - 4 * _s, _y + 9 * _s, _x + 8 * _s, _y + 9 * _s, _x + 2 * _s, _y - 12 * _s, false);
                draw_set_color(make_color_rgb(255, 230, 80));
                draw_triangle(_x - 1 * _s, _y + 9 * _s, _x + 5 * _s, _y + 9 * _s, _x + 2 * _s, _y - 3 * _s, false);
            }
            else
            {
                draw_set_color(make_color_rgb(150, 235, 255));                 // floco de neve
                for (var n = 0; n < 3; n++)
                {
                    var _an = 30 + n * 60;
                    draw_line_width(_x + 2 * _s + lengthdir_x(9 * _s, _an), _y + lengthdir_y(9 * _s, _an),
                                    _x + 2 * _s - lengthdir_x(9 * _s, _an), _y - lengthdir_y(9 * _s, _an), 2 * _s);
                }
                draw_set_color(c_white);
                draw_circle(_x + 2 * _s, _y, 2 * _s, false);
            }
        break;

        // ---------------- COURO: pele de animal com costuras ----------------
        case "couro":
            desenha_poligono(_x, _y, _s,
                [-16, -6,  -9, -15,  0, -10,  9, -15,  16, -6,  11, 0,
                  16,  8,   7,  14,  0,   9, -7,  14, -16,  8, -11, 0],
                _cor, _escuro);
            draw_set_color(_claro);
            draw_line_width(_x - 5 * _s, _y - 3 * _s, _x + 5 * _s, _y - 3 * _s, 1.5 * _s);
            draw_line_width(_x - 4 * _s, _y + 3 * _s, _x + 4 * _s, _y + 3 * _s, 1.5 * _s);
        break;

        // ---------------- qualquer item novo sem desenho: bolinha na cor dele ----------------
        default:
            draw_set_color(_cor);
            draw_circle(_x, _y, 12 * _s, false);
            draw_set_color(c_white);
            draw_circle(_x, _y, 12 * _s, true);
        break;
    }

    draw_set_color(c_white);
    draw_set_alpha(1);
}
