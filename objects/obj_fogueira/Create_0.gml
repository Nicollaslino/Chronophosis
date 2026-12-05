event_inherited();          // mantém a época da decoração

sprite_index = -1;          // a fogueira é desenhada por código
mask_index   = -1;

chave   = room_get_name(room) + "_" + string(floor(x)) + "_" + string(floor(y));
usada   = false;            // usada = acesa
checado = false;
