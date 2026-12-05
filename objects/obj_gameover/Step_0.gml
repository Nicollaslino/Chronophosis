alpha = min(alpha + 0.02, 0.85);

if (espera > 0) { espera--; exit; }

if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))
 || keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")))
{
    sel = 1 - sel;
}

if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))
{
    if (sel == 0) room_restart();      // mantém XP, habilidades e itens
    else          room_goto(Rm_Menu);  // o menu zera tudo ao começar novo jogo
}