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
draw_text_transformed(_gw / 2, 50, "INVENTARIO", 1.6, 1.6, 0);

var _tam = 80;
var _esp = 8;
var _gx  = _gw / 2 - 360;
var _gy  = 110;

// Espaços
for (var i = 0; i < global.inv_max; i++)
{
    var _cx = _gx + (i mod colunas) * (_tam + _esp);
    var _cy = _gy + (i div colunas) * (_tam + _esp);

    draw_set_color(make_color_rgb(40, 40, 55));
    draw_rectangle(_cx, _cy, _cx + _tam, _cy + _tam, false);

    if (i < array_length(global.inv))
    {
        var _sl = global.inv[i];
        var _si = item_info(_sl.id);

        desenha_icone_item(_sl.id, _cx + _tam / 2, _cy + 29, 1);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_text_transformed(_cx + _tam / 2, _cy + 60, _si.curto, 0.8, 0.8, 0);

        if (_si.empilha)
        {
            draw_set_halign(fa_right);
            draw_set_color(c_yellow);
            draw_text(_cx + _tam - 4, _cy + 12, "x" + string(_sl.qtd));
        }

        if (global.arma == _sl.id || global.armadura == _sl.id)
        {
            draw_set_halign(fa_left);
            draw_set_color(c_lime);
            draw_text(_cx + 5, _cy + 5, "E");
        }
    }

    draw_set_color((i == sel) ? c_yellow : c_gray);
    draw_rectangle(_cx, _cy, _cx + _tam, _cy + _tam, true);
    if (i == sel) draw_rectangle(_cx + 1, _cy + 1, _cx + _tam - 1, _cy + _tam - 1, true);
}

// Painel da direita
var _ix = _gx + colunas * (_tam + _esp) + 30;
var _iy = _gy;
draw_set_halign(fa_left);
draw_set_valign(fa_top);

if (sel < array_length(global.inv))
{
    var _sel_s = global.inv[sel];
    var _sel_i = item_info(_sel_s.id);

    draw_set_color(c_yellow);
    draw_text_transformed(_ix, _iy, _sel_i.nome, 1.3, 1.3, 0);
    draw_set_color(c_white);
    draw_text_ext(_ix, _iy + 34, _sel_i.desc, 20, 320);

    var _acao = "";
    switch (_sel_i.tipo)
    {
        case "pocao":    _acao = "[Enter] Usar"; break;
        case "arma":     _acao = (global.arma == _sel_s.id)     ? "[Enter] Desequipar" : "[Enter] Equipar"; break;
        case "armadura": _acao = (global.armadura == _sel_s.id) ? "[Enter] Remover"    : "[Enter] Equipar"; break;
		case "material": _acao = "[Enter] Criar armadura (5 couros)"; break;


    }
    draw_set_color(c_lime);
    draw_text(_ix, _iy + 120, _acao);
}
else
{
    draw_set_color(c_gray);
    draw_text(_ix, _iy, "Espaco vazio");
}

// Status
if (instance_exists(obj_player))
{
    var _p   = obj_player;
    var _red = 1 - (1 - global.h_resist * 0.1) * (1 - reducao_armadura());

    draw_set_color(c_white);
    draw_text(_ix, _iy + 180, "Vida: "   + string_format(_p.vida, 1, 1) + " / " + string(_p.max_vida));
    draw_text(_ix, _iy + 202, "Mana: "   + string(floor(global.mana)) + " / " + string(global.mana_max));
    draw_text(_ix, _iy + 224, "Ataque: " + string_format(_p.dano_ataque, 1, 1));
    draw_text(_ix, _iy + 246, "Reducao de dano: " + string(round(_red * 100)) + "%");
    draw_text(_ix, _iy + 268, "Arma: " + ((global.arma == "arco") ? "Arco" : "Espada"));
}

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(c_ltgray);
draw_text(_gw / 2, _gh - 40, "Setas/WASD: mover   |   Enter: usar/equipar   |   I ou Esc: fechar");

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_set_alpha(1);
