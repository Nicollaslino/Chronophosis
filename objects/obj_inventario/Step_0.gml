if (espera > 0) { espera--; exit; }

if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("I")))
{
    global.menu_cd = 10;
    instance_destroy();
    exit;
}

var _dx = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")));
var _dy = (keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S"))) - (keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W")));

if (_dx != 0) sel = clamp(sel + _dx, 0, global.inv_max - 1);
if (_dy != 0) sel = clamp(sel + _dy * colunas, 0, global.inv_max - 1);

if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))
{
    if (sel < array_length(global.inv)) inv_usar(sel);
}
