depth  = -10001;
sel    = 0;     // nó selecionado
espera = 2;     // ignora os primeiros frames (a mesma tecla K que abriu)

// Uma cor para cada tipo de melhoria
var _c_combate = make_color_rgb(225, 85, 65);     // vermelho
var _c_vida    = make_color_rgb(70, 190, 95);     // verde
var _c_tempo   = make_color_rgb(170, 115, 235);   // roxo
var _c_fogo    = make_color_rgb(255, 150, 30);    // laranja
var _c_gelo    = make_color_rgb(90, 200, 255);    // azul gelo

legenda = [
    { nome: "Combate",    cor: _c_combate },
    { nome: "Vitalidade", cor: _c_vida },
    { nome: "Tempo",      cor: _c_tempo },
    { nome: "Fogo",       cor: _c_fogo },
    { nome: "Gelo",       cor: _c_gelo }
];

// col/lin = posição na grade
// req = nó "pai" (-1 = nasce da raiz, -2 = todos os atributos no máximo)
// req_lv = nível que o pai precisa ter
// livro = item necessário no inventário ("" = nenhum)
// magia = true para os nós de Fogo/Gelo (não contam como "atributo" da Cura)
nos = [
    // 0
    { nome: "Ataque",      cor: _c_combate, desc: "+0,5 de dano por nivel.",
      max: 3, col: 0, lin: 0, req: -1, req_lv: 0, nivel_min: 1, livro: "", magia: false },
    // 1
    { nome: "Resistencia", cor: _c_combate, desc: "Recebe 10% menos dano por nivel.",
      max: 3, col: 0, lin: 1, req:  0, req_lv: 1, nivel_min: 2, livro: "", magia: false },
    // 2
    { nome: "Vida",        cor: _c_vida,    desc: "+1 coracao de vida maxima por nivel.",
      max: 3, col: 1, lin: 0, req: -1, req_lv: 0, nivel_min: 1, livro: "", magia: false },
    // 3
    { nome: "Cura (Q)",    cor: _c_vida,    desc: "Tecla Q: recupera vida por nivel. Recarga de 1:10.",
      max: 2, col: 2, lin: 2, req: -2, req_lv: 0, nivel_min: 1, livro: "", magia: false },
    // 4
    { nome: "Fogo",        cor: _c_fogo,    desc: "Aumenta o dano da bola de fogo (+0,25x do seu ataque por nivel).",
      max: 2, col: 3, lin: 0, req: -1, req_lv: 0, nivel_min: 1, livro: "livro_fogo", magia: true },
    // 5
    { nome: "Gelo",        cor: _c_gelo,    desc: "Requer Resfriamento. Aumenta o tempo do resfriamento: 3 s / 5 s (niveis 1 / 2).",
      max: 2, col: 4, lin: 1, req:  8, req_lv: 1, nivel_min: 1, livro: "livro_gelo", magia: true },
    // 6
    { nome: "Queimadura",  cor: _c_fogo,    desc: "Requer Fogo nivel 2. A bola de fogo passa a queimar: o inimigo perde 8% da vida a cada 7 s (por 21 s) e causa 50% menos dano.",
      max: 1, col: 3, lin: 1, req:  4, req_lv: 2, nivel_min: 1, livro: "", magia: true },
    // 7
    { nome: "Congelamento", cor: _c_gelo,   desc: "Requer Gelo nivel 2. O raio de gelo passa a congelar o inimigo (parado) por 2 s.",
      max: 1, col: 4, lin: 2, req:  5, req_lv: 2, nivel_min: 1, livro: "", magia: true },
    // 8
    { nome: "Resfriamento", cor: _c_gelo,   desc: "Desbloqueia o resfriamento: o inimigo atingido pelo raio de gelo fica azul e lento por 1 s. Depois, os niveis do Gelo aumentam o tempo.",
      max: 1, col: 4, lin: 0, req: -1, req_lv: 0, nivel_min: 1, livro: "livro_gelo", magia: true }
];


get_lv = function(_i)
{
    switch (_i)
    {
        case 0: return global.h_ataque;
        case 1: return global.h_resist;
        case 2: return global.h_vida;
        case 3: return global.h_cura;
        case 4: return global.h_fogo;
        case 5: return global.h_gelo;
        case 6: return global.h_queima;
        case 7: return global.h_congela;
		case 8: return global.h_resfria;
    }
    return 0;
}

add_lv = function(_i)
{
    switch (_i)
    {
        case 0: global.h_ataque++;   break;
        case 1: global.h_resist++;   break;
        case 2: global.h_vida++;     break;
        case 3: global.h_cura++;     break;
        case 4: global.h_fogo++;     break;
        case 5: global.h_gelo++;     break;
        case 6: global.h_queima++;   break;
        case 7: global.h_congela++;  break;
		case 8: global.h_resfria++;  break;
    }
}

// "atributos" = tudo, menos a própria Cura e os nós de magia
todos_outros_maximos = function()
{
    for (var i = 0; i < array_length(nos); i++)
    {
        if (nos[i].req == -2 || nos[i].magia) continue;
        if (get_lv(i) < nos[i].max) return false;
    }
    return true;
}

// true se os requisitos do nó (pai, livro, nível) estão cumpridos
requisitos_ok = function(_i)
{
    var _n = nos[_i];
    if (global.nivel < _n.nivel_min)                           return false;
    if (_n.livro != "" && inv_count(_n.livro) <= 0)            return false;
    if (_n.req >= 0 && get_lv(_n.req) < _n.req_lv)             return false;
    if (_n.req == -2 && !todos_outros_maximos())               return false;
    return true;
}

// Devolve "" se pode comprar, ou o motivo de não poder
motivo_bloqueio = function(_i)
{
    var _n = nos[_i];
    if (get_lv(_i) >= _n.max)                                  return "Nivel maximo";
    if (global.nivel < _n.nivel_min)                           return "Requer nivel " + string(_n.nivel_min) + " do personagem";
    if (_n.livro != "" && inv_count(_n.livro) <= 0)            return "Requer o " + item_info(_n.livro).nome;
    if (_n.req >= 0 && get_lv(_n.req) < _n.req_lv)             return "Requer " + nos[_n.req].nome + " nivel " + string(_n.req_lv);
    if (_n.req == -2 && !todos_outros_maximos())               return "Requer todos os outros atributos no maximo";
    if (global.pontos <= 0)                                    return "Sem pontos de habilidade";
    return "";
}

pos_x = function(_n) { return display_get_gui_width() / 2 + (_n.col - 2) * 190; }
pos_y = function(_n) { return 200 + _n.lin * 130; }

