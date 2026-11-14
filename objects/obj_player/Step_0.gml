global.bloqueio_cena1 = false;

// No topo do Step do obj_player:
if (room == Cena1)
{
    instance_activate_object(obj_colisao_passado);
    instance_activate_object(obj_colisao_presente);

    // Verifica se há obstáculo na época OPOSTA à atual
    var _alvo = (!global.no_passado) ? obj_colisao_passado : obj_colisao_presente;

    if (room == Cena1 && !global.no_passado && keyboard_check_pressed(ord("E")))
{
    instance_activate_object(obj_colisao_passado);

    if (place_meeting(x, y, obj_colisao_passado) || 
        place_meeting(x + 8, y, obj_colisao_passado) || 
        place_meeting(x - 8, y, obj_colisao_passado) || 
        place_meeting(x, y + 8, obj_colisao_passado) || 
        place_meeting(x, y - 8, obj_colisao_passado))
    {
        global.aviso_tempo_timer = 120;
    }

    instance_deactivate_object(obj_colisao_passado);
}

}


if (invencivel_timer > 0)
{
    invencivel_timer--;
    image_alpha = (invencivel_timer % 4 < 2) ? 0.5 : 1;
}
else
{
    image_alpha = 1;
}

// Procura se o obj_fim existe na fase
if (instance_exists(obj_fim)) {
    var distancia = distance_to_object(obj_fim);
    if (distancia < 10) {
        room_goto(Cena2);
    }
}

// Inputs
up     = keyboard_check(vk_up) or keyboard_check(ord("W"));
down   = keyboard_check(vk_down) or keyboard_check(ord("S"));
right  = keyboard_check(vk_right)  or keyboard_check(ord("D"));
left   = keyboard_check(vk_left) or  keyboard_check(ord("A"));
attack = keyboard_check_pressed(vk_space) or keyboard_check_pressed(ord("J"));

// Rodar maquina de estados
roda_estado()

depth = -y;