if (menu_aberto()) exit;

event_inherited();

if (!variable_instance_exists(id, "congelado") || congelado <= 0) anim_t++;

// guarda a ultima posicao de chao valido (plano B no drop)
if (!dead && inimigo_pos_valida(x, y))
{
    ult_chao_x = x;
    ult_chao_y = y;
}

if (recarga > 0) recarga--;

if (dead && timer_morte > 0)
{
    timer_morte--;
    if (timer_morte <= 0) instance_destroy();
}
