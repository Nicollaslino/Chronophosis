if (instance_number(obj_item_tempo) > 1)
{
    instance_destroy();
    exit;
}

global.no_passado = false;
global.aviso_tempo_timer = 0;
global.flash_tempo_alpha = 0; // Controla a opacidade do flash da viagem
