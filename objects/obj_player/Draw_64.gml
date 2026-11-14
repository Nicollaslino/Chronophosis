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

// 3. Aviso de viagem bloqueada (Ajustado para caber inteiro na Cena1 e Cena2)
if (variable_global_exists("aviso_tempo_timer") && global.aviso_tempo_timer > 0)
{
    var _texto  = "Nao e possivel viajar aqui!";
    var _escala = (_gui_w < 600) ? 0.5 : 0.9; // Reduz o tamanho se a janela/GUI for pequena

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

// Reseta configurações
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
