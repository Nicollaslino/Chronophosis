var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

draw_set_font(-1);
draw_set_alpha(0.88);
draw_set_color(c_black);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(c_white);
draw_text_transformed(_gw / 2, 36, "ARVORE DE HABILIDADES", 1.6, 1.6, 0);
draw_set_color(c_yellow);
draw_text_transformed(_gw / 2, 72, "Nivel " + string(global.nivel) + "   |   Pontos: " + string(global.pontos)
    + "   |   XP " + string(global.xp) + "/" + string(global.xp_prox), 1.1, 1.1, 0);

// Legenda das cores
var _lw = 130;
var _lx = _gw / 2 - (array_length(legenda) * _lw) / 2;
draw_set_halign(fa_left);
for (var i = 0; i < array_length(legenda); i++)
{
    var _px = _lx + i * _lw;
    draw_set_color(legenda[i].cor);
    draw_rectangle(_px, 98, _px + 14, 112, false);
    draw_set_color(c_white);
    draw_text(_px + 20, 105, legenda[i].nome);
}
draw_set_halign(fa_center);

var _bw = 170;
var _bh = 80;
var _rx = _gw / 2;
var _ry = 140;

// Raiz
draw_set_color(c_white);
draw_circle(_rx, _ry, 8, false);

// Linhas (por baixo das caixas)
for (var i = 0; i < array_length(nos); i++)
{
    var _n  = nos[i];
    var _nx = pos_x(_n);
    var _ny = pos_y(_n);

    if (_n.req == -1)
    {
        draw_set_color(merge_color(c_gray, _n.cor, 0.5));
        draw_line_width(_rx, _ry, _nx, _ny - _bh / 2, 3);
    }
    else if (_n.req == -2)
    {
        // a Cura nasce da Resistencia (1), da Vida (2) 
        var _origens = [1, 2];
        for (var k = 0; k < array_length(_origens); k++)
        {
            var _o = nos[_origens[k]];
            draw_set_color((get_lv(_origens[k]) >= _o.max) ? _n.cor : c_gray);
            draw_line_width(pos_x(_o), pos_y(_o) + _bh / 2, _nx, _ny - _bh / 2, 3);
        }
    }
    else
    {
        var _p = nos[_n.req];
        draw_set_color((get_lv(_n.req) >= _n.req_lv) ? _n.cor : c_gray);
        draw_line_width(pos_x(_p), pos_y(_p) + _bh / 2, _nx, _ny - _bh / 2, 3);
    }
}

// Caixas
for (var i = 0; i < array_length(nos); i++)
{
    var _n    = nos[i];
    var _nx   = pos_x(_n);
    var _ny   = pos_y(_n);
    var _lv   = get_lv(i);
    var _lib  = (motivo_bloqueio(i) == "");                 // dá para comprar agora
    var _trav = (_lv == 0) && !requisitos_ok(i);            // requisitos não cumpridos

    // fundo (usa a cor do tipo; mais forte = mais evoluído)
    var _fundo;
    if (_lv >= _n.max)  _fundo = merge_color(c_black, _n.cor, 0.75);   // máximo
    else if (_lv > 0)   _fundo = merge_color(c_black, _n.cor, 0.45);   // comprado
    else if (_trav)     _fundo = make_color_rgb(35, 35, 35);           // travado
    else                _fundo = merge_color(c_black, _n.cor, 0.22);   // disponível
    draw_set_color(_fundo);
    draw_rectangle(_nx - _bw / 2, _ny - _bh / 2, _nx + _bw / 2, _ny + _bh / 2, false);

    // borda (amarela = selecionado; verde = dá pra comprar agora; senão a cor do tipo)
    if (i == sel)       draw_set_color(c_yellow);
    else if (_lib)      draw_set_color(c_lime);
    else if (_trav)     draw_set_color(c_dkgray);
    else                draw_set_color(_n.cor);
    draw_rectangle(_nx - _bw / 2, _ny - _bh / 2, _nx + _bw / 2, _ny + _bh / 2, true);
    if (i == sel) draw_rectangle(_nx - _bw / 2 + 1, _ny - _bh / 2 + 1, _nx + _bw / 2 - 1, _ny + _bh / 2 - 1, true);

    // texto
    draw_set_color(_trav ? c_gray : c_white);
    draw_text_transformed(_nx, _ny - 14, _n.nome, 1.1, 1.1, 0);
    draw_set_color(_trav ? c_dkgray : c_yellow);
    draw_text(_nx, _ny + 16, string(_lv) + " / " + string(_n.max));
}

// Painel de descrição
var _sn = nos[sel];
var _mb = motivo_bloqueio(sel);

draw_set_color(_sn.cor);
draw_text_transformed(_gw / 2, _gh - 165, _sn.nome, 1.3, 1.3, 0);

draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text_ext_transformed(_gw / 2, _gh - 146, _sn.desc, 22, (_gw - 160) / 1.1, 1.1, 1.1, 0);
draw_set_valign(fa_middle);

if (_mb == "")
{
    draw_set_color(c_lime);
    draw_text(_gw / 2, _gh - 76, "[Enter] Comprar (custa 1 ponto)");
}
else
{
    draw_set_color(c_orange);
    draw_text(_gw / 2, _gh - 76, _mb);
}

draw_set_color(c_ltgray);
draw_text(_gw / 2, _gh - 44, "Setas/WASD: mover   |   Enter: comprar   |   K ou Esc: fechar");

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_set_alpha(1);
