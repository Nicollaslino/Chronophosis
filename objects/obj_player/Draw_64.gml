var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

// 1. Filtro azulado no passado
if (variable_global_exists("no_passado") && global.no_passado)
{
    draw_set_alpha(0.15);
    draw_set_color(make_color_rgb(70, 130, 220));
    draw_rectangle(0, 0, _gui_w, _gui_h, false);
}

// 2. Flash luminoso na transição
if (variable_global_exists("flash_tempo_alpha") && global.flash_tempo_alpha > 0)
{
    draw_set_alpha(global.flash_tempo_alpha);
    draw_set_color(global.no_passado ? c_aqua : c_white);
    draw_rectangle(0, 0, _gui_w, _gui_h, false);
}

// 3. Aviso de viagem bloqueada
if (variable_global_exists("aviso_tempo_timer") && global.aviso_tempo_timer > 0)
{
    var _texto  = "Nao e possivel viajar aqui!";
    var _escala = (_gui_w < 600) ? 0.5 : 0.9; //Reduz o tamanho se a janela for pequena

    var _texto_w = string_width(_texto) * _escala;
    var _texto_h = string_height(_texto) * _escala;
    var _padding = 6;

    var _cx = _gui_w * 0.5;
    var _cy = _gui_h * 0.85;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // Caixa preta
    draw_set_alpha(0.85);
    draw_set_color(c_black);
    draw_rectangle(
        _cx - (_texto_w * 0.5) - _padding,
        _cy - (_texto_h * 0.5) - _padding,
        _cx + (_texto_w * 0.5) + _padding,
        _cy + (_texto_h * 0.5) + _padding,
        false
    );

    // Texto amarelo
    draw_set_alpha(1);
    draw_set_color(c_yellow);
    draw_text_transformed(_cx, _cy, _texto, _escala, _escala, 0);
}
#region HUD
draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _hx = 20;
var _hy = 20;

// --- Vida: cada bloco enche proporcionalmente (aceita vida fracionada) ---
for (var i = 0; i < max_vida; i++)
{
    var _bx = _hx + i * 34;

    draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(_bx - 2, _hy - 2, _bx + 26, _hy + 26, false);

    draw_set_alpha(1);
    draw_set_color(c_dkgray);
    draw_rectangle(_bx, _hy, _bx + 24, _hy + 24, false);

    var _cheio = clamp(vida - i, 0, 1);
    if (_cheio > 0)
    {
        draw_set_color(c_red);
        draw_rectangle(_bx, _hy, _bx + 24 * _cheio, _hy + 24, false);
    }
}

// --- Época atual ---
var _passado = (variable_global_exists("no_passado") && global.no_passado);
var _txt_era = _passado ? "PASSADO" : "PRESENTE";

draw_set_color(c_black);
draw_text_transformed(_hx + 1, _hy + 41, _txt_era, 1.2, 1.2, 0);
draw_set_color(_passado ? c_aqua : c_white);
draw_text_transformed(_hx,     _hy + 40, _txt_era, 1.2, 1.2, 0);

// --- Viagem no tempo: texto + barra de recarga ---
var _cd     = global.tempo_cd;
var _cd_max = max(180, 480 - global.h_cooldown * 60);

if (_cd > 0)
{
    draw_set_color(c_orange);
    draw_text(_hx, _hy + 68, "Tempo: " + string_format(_cd / game_get_speed(gamespeed_fps), 1, 1) + "s");
}

draw_set_color(c_black);
draw_rectangle(_hx, _hy + 90, _hx + 160, _hy + 96, false);
draw_set_color((_cd > 0) ? c_orange : c_aqua);
draw_rectangle(_hx, _hy + 90, _hx + 160 * clamp(1 - _cd / _cd_max, 0, 1), _hy + 96, false);

// --- Cura (só aparece depois de comprar a habilidade) ---
if (global.h_cura > 0)
{
    var _cura_max = game_get_speed(gamespeed_fps) * 70;

    draw_set_color(c_black);
    draw_rectangle(_hx, _hy + 108, _hx + 160, _hy + 114, false);
    draw_set_color((global.cura_cd > 0) ? c_orange : c_lime);
    draw_rectangle(_hx, _hy + 108, _hx + 160 * clamp(1 - global.cura_cd / _cura_max, 0, 1), _hy + 114, false);

    if (global.cura_cd > 0)
    {
        var _seg = ceil(global.cura_cd / game_get_speed(gamespeed_fps));
        draw_set_color(c_ltgray);
        draw_text(_hx + 170, _hy + 102, string(_seg div 60) + ":" + (((_seg mod 60) < 10) ? "0" : "") + string(_seg mod 60));
    }
}


// --- Barra de XP embaixo da tela ---
var _xw  = 360;
var _xx  = _gui_w / 2 - _xw / 2;
var _xy  = _gui_h - 36;

draw_set_alpha(0.7);
draw_set_color(c_black);
draw_rectangle(_xx - 2, _xy - 2, _xx + _xw + 2, _xy + 12, false);
draw_set_alpha(1);
draw_set_color(c_purple);
draw_rectangle(_xx, _xy, _xx + _xw * clamp(global.xp / global.xp_prox, 0, 1), _xy + 10, false);

draw_set_halign(fa_center);
draw_set_color(c_white);
var _dica_k = (global.pontos > 0) ? ("   " + string(global.pontos) + " ponto(s) para gastar!") : "";
draw_text(_gui_w / 2, _xy - 22, "Nv " + string(global.nivel) + "   XP " + string(global.xp) + "/" + string(global.xp_prox) + _dica_k);

// --- Aviso de subida de nível ---
if (global.levelup_timer > 0)
{
    draw_set_valign(fa_middle);
    draw_set_color(c_black);
    draw_text_transformed(_gui_w / 2 + 2, 122, "NIVEL " + string(global.nivel) + "!", 2, 2, 0);
    draw_set_color(c_yellow);
    draw_text_transformed(_gui_w / 2,     120, "NIVEL " + string(global.nivel) + "!", 2, 2, 0);
}
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// --- Mana ---
draw_set_color(c_black);
draw_rectangle(_hx, _hy + 31, _hx + 160, _hy + 38, false);
draw_set_color(c_blue);
draw_rectangle(_hx, _hy + 31, _hx + 160 * clamp(global.mana / global.mana_max, 0, 1), _hy + 38, false);

// --- Equipamento e atalhos (canto inferior esquerdo) ---
var _ex = 20;
var _ey = _gui_h - 100;
var _txt_arma = (global.arma == "arco") ? ("Arco (" + string(inv_count("flecha")) + ")") : "Espada";

draw_set_color(c_white);
draw_text(_ex, _ey,      "Arma: " + _txt_arma);
draw_text(_ex, _ey + 20, "Pocoes: " + string(inv_count("pocao")));

var _magias = "";
if (inv_count("livro_fogo") > 0) _magias += "Fogo  ";
if (inv_count("livro_gelo") > 0) _magias += "Gelo";
if (_magias != "") draw_text(_ex, _ey + 40, "Magias: " + _magias);

// --- Mensagem de itens ---
if (global.msg_timer > 0)
{
    var _mw = string_width(global.msg_texto) + 28;
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(0.8);
    draw_set_color(c_black);
    draw_rectangle(_gui_w / 2 - _mw / 2, _gui_h * 0.70 - 15, _gui_w / 2 + _mw / 2, _gui_h * 0.70 + 15, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_text(_gui_w / 2, _gui_h * 0.70, global.msg_texto);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

#endregion



//Reseta configurações
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);


// ===== TELA FINAL =====
if (room == Neve && variable_instance_exists(id, "fim_timer"))
{
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    draw_set_halign(fa_center);

    if (fim_timer >= game_get_speed(gamespeed_fps) * 5)
    {
        draw_set_color(c_black);
        draw_rectangle(0, 0, _gw, _gh, false);
        draw_set_color(c_yellow);
        draw_text_transformed(_gw / 2, _gh * 0.30, "PARABENS!", 4, 4, 0);
        draw_set_color(c_white);
        draw_text_transformed(_gw / 2, _gh * 0.50, "Voce completou o jogo", 2, 2, 0);
        draw_text_transformed(_gw / 2, _gh * 0.60, "Obrigado por jogar!", 2, 2, 0);
        draw_text(_gw / 2, _gh * 0.80, "Aperte ENTER para voltar ao menu");
    }

    draw_set_halign(fa_left);
    draw_set_color(c_white);
}