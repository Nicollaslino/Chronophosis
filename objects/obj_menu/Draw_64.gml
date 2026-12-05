var _gw  = display_get_gui_width();
var _gh  = display_get_gui_height();
var cx   = _gw / 2;
var cy   = _gh / 2;
var _seg = current_time / 1000;
var espacamento = 60;

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// ===================== FUNDO: DEGRADÊ DE AZUIS =====================
var _c1 = make_color_rgb(5, 12, 44);
var _c2 = make_color_rgb(18, 62, 140);
var _c3 = make_color_rgb(40, 130, 200);
draw_rectangle_color(0, 0,          _gw, _gh * 0.55, _c1, _c1, _c2, _c2, false);
draw_rectangle_color(0, _gh * 0.55, _gw, _gh,        _c2, _c2, _c3, _c3, false);

draw_set_color(c_aqua);
for (var j = 0; j < 6; j++)
{
    draw_set_alpha(0.025);
    draw_circle(cx, cy * 0.75, 380 - j * 55, false);
}

// ===================== RELÓGIOS =====================
for (var i = 0; i < array_length(relogios); i++)
{
    var _rel = relogios[i];
    var _x   = _rel.fx * _gw + sin(_seg * 0.4 + _rel.flut) * 14;
    var _y   = _rel.fy * _gh + cos(_seg * 0.5 + _rel.flut) * 10;
    var _rr  = _rel.r;

    draw_set_color(_rel.cor);
    draw_set_alpha(_rel.alpha * 0.35);
    draw_circle(_x, _y, _rr, false);

    draw_set_alpha(min(1, _rel.alpha + 0.15));
    var _esp = max(1, round(_rr * 0.03));
    for (var k = 0; k < _esp; k++) draw_circle(_x, _y, _rr - k, true);

    for (var h = 0; h < 12; h++)
    {
        var _ang    = h * 30;
        var _grande = (h mod 3 == 0);
        var _ini    = _grande ? 0.78 : 0.86;
        draw_line_width(_x + lengthdir_x(_rr * _ini, _ang), _y + lengthdir_y(_rr * _ini, _ang),
                        _x + lengthdir_x(_rr * 0.94, _ang), _y + lengthdir_y(_rr * 0.94, _ang),
                        _grande ? max(1, _rr * 0.03) : 1);
    }

    var _am = _rel.fase + _seg * _rel.vel;
    var _ah = _rel.fase / 12 + _seg * _rel.vel / 12;
    draw_set_alpha(min(1, _rel.alpha + 0.25));
    draw_line_width(_x, _y, _x + lengthdir_x(_rr * 0.72, _am), _y + lengthdir_y(_rr * 0.72, _am), max(1, _rr * 0.025));
    draw_line_width(_x, _y, _x + lengthdir_x(_rr * 0.48, _ah), _y + lengthdir_y(_rr * 0.48, _ah), max(2, _rr * 0.045));
    draw_circle(_x, _y, max(2, _rr * 0.05), false);
}
draw_set_alpha(1);

//TELA DE CONTROLES (tela 2)
if (tela == 2)
{
    draw_set_font(-1);

    var _topo = 112;
    var _alt  = clamp((_gh - _topo - 70) / array_length(controles), 18, 32);
    var _esc  = clamp(_alt / 24, 0.8, 1.3);

    // mede o texto mais largo de cada coluna
    var _w_tecla = 0;
    var _w_acao  = 0;
    for (var m = 0; m < array_length(controles); m++)
    {
        var _cm = controles[m];
        if (_cm[0] != "")
        {
            _w_tecla = max(_w_tecla, string_width(_cm[0]));
            _w_acao  = max(_w_acao,  string_width(_cm[1]));
        }
    }

    // se não couber na tela, diminui o texto
    var _lim = _gw / 2 - 16;                                   // meia-largura máxima da caixa
    var _ext = max(_w_tecla * _esc + 10, _w_acao * _esc + 20); // quanto o texto avança para cada lado
    if (_ext + 50 > _lim)
    {
        _esc *= (_lim - 50) / _ext;
        _ext  = max(_w_tecla * _esc + 10, _w_acao * _esc + 20);
    }
    var _meia = min(max(380, _ext + 50), _lim);                // meia-largura da caixa

    // caixa
    draw_set_alpha(0.85);
    draw_set_color(make_color_rgb(4, 14, 44));
    draw_rectangle(cx - _meia, 24, cx + _meia, _gh - 24, false);
    draw_set_alpha(1);
    draw_set_color(c_aqua);
    draw_rectangle(cx - _meia, 24, cx + _meia, _gh - 24, true);

    // título
    draw_set_font(fnt_menu);
    draw_set_color(c_black);
    draw_text(cx + 2, 62, "Controles");
    draw_set_color(c_aqua);
    draw_text(cx, 60, "Controles");

    // linhas
    draw_set_font(-1);
    for (var i = 0; i < array_length(controles); i++)
    {
        var _ly = _topo + i * _alt;
        var _c  = controles[i];

        if (_c[0] == "")
        {
            draw_set_halign(fa_left);
            draw_set_color(c_yellow);
            draw_text_transformed(cx - _meia + 30, _ly, _c[1], _esc, _esc, 0);
        }
        else
        {
            draw_set_halign(fa_right);
            draw_set_color(c_aqua);
            draw_text_transformed(cx - 10, _ly, _c[0], _esc, _esc, 0);

            draw_set_halign(fa_left);
            draw_set_color(c_white);
            draw_text_transformed(cx + 20, _ly, _c[1], _esc, _esc, 0);
        }
    }

    draw_set_halign(fa_center);
    draw_set_color(c_ltgray);
    draw_text(cx, _gh - 44, "Enter ou Esc: voltar");

    draw_set_color(c_white);
    exit;
}

// ===================== TÍTULO EM DESTAQUE =====================
draw_set_font(fnt_titulo);

var _titulo = "Chronophosis";

var _livre = (cy - 70) - 40;
var _esc_t = min(1.9, _livre / string_height(_titulo), (_gw * 0.9) / string_width(_titulo));
_esc_t    *= (1 + sin(_seg * 2) * 0.02);
var _ty    = (40 + (cy - 70)) / 2;

draw_set_color(c_aqua);
for (var d = 0; d < 3; d++)
{
    draw_set_alpha(0.07);
    for (var a1 = 0; a1 < 360; a1 += 30)
    {
        draw_text_transformed(cx + lengthdir_x(10 + d * 6, a1), _ty + lengthdir_y(10 + d * 6, a1), _titulo, _esc_t, _esc_t, 0);
    }
}

draw_set_alpha(1);
draw_set_color(make_color_rgb(4, 16, 55));
for (var a2 = 0; a2 < 360; a2 += 45)
{
    draw_text_transformed(cx + lengthdir_x(4, a2), _ty + lengthdir_y(4, a2), _titulo, _esc_t, _esc_t, 0);
}

draw_text_transformed_color(cx, _ty, _titulo, _esc_t, _esc_t, 0,
    c_white, c_white, make_color_rgb(120, 205, 255), make_color_rgb(120, 205, 255), 1);

// ===================== OPÇÕES (função que desenha uma opção) =====================
draw_set_font(fnt_menu);

var _opcao = function(_ox, _oy, _txt, _sel, _ativo, _meia_larg)
{
    if (_sel && _ativo)
    {
        draw_set_alpha(0.28);
        draw_set_color(c_aqua);
        draw_rectangle(_ox - _meia_larg, _oy - 28, _ox + _meia_larg, _oy + 28, false);
        draw_set_alpha(1);
        draw_set_color(c_white);
        draw_rectangle(_ox - _meia_larg, _oy - 28, _ox + _meia_larg, _oy + 28, true);
    }

    draw_set_color(make_color_rgb(2, 12, 40));
    draw_text(_ox + 2, _oy + 2, _txt);

    if (!_ativo)      draw_set_color(make_color_rgb(90, 115, 150));          // desativada
    else if (_sel)    draw_set_color(c_white);
    else              draw_set_color(make_color_rgb(170, 205, 245));
    draw_text(_ox, _oy, _txt);
}

// ---------- tela 0: menu principal ----------
if (tela == 0)
{
    for (var o = 0; o < max_opcoes; o++)
    {
        // "Continuar" aparece apagada se não houver save
        _opcao(cx, cy + o * espacamento, opcoes[o], o == index_selecionado, (o != 0) || tem_save_arq, 190);
    }
}

//tela 1: opções
if (tela == 1)
{
    var _txt_cfg = ["Controles", "Tela: " + ((modo_tela == 0) ? "Janela" : "Sem bordas"), "Voltar"];

    for (var o2 = 0; o2 < array_length(_txt_cfg); o2++)
    {
        _opcao(cx, cy + o2 * espacamento, _txt_cfg[o2], o2 == index_cfg, true, 230);
    }

    draw_set_font(-1);
    draw_set_color(c_ltgray);
    draw_text(cx, _gh - 40, "Enter ou setas: alternar   |   Esc: voltar");
}


//tela 3: confirmar novo jogo
if (tela == 3)
{
    draw_set_alpha(0.88);
    draw_set_color(make_color_rgb(4, 14, 44));
    draw_rectangle(cx - 330, cy - 30, cx + 330, cy + 200, false);
    draw_set_alpha(1);
    draw_set_color(c_aqua);
    draw_rectangle(cx - 330, cy - 30, cx + 330, cy + 200, true);

    draw_set_font(-1);
    draw_set_color(c_white);
    draw_text(cx, cy + 12, "Ja existe um jogo salvo.");
    draw_text(cx, cy + 40, "Comecar um novo jogo apaga esse progresso. Continuar?");

    draw_set_font(fnt_menu);
    _opcao(cx - 120, cy + 125, "Sim", index_conf == 0, true, 90);
    _opcao(cx + 120, cy + 125, "Nao", index_conf == 1, true, 90);
}

// restaura o padrão
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

