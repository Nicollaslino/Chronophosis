event_inherited();

// 1. Primeiro descobre a camada enquanto ela ainda não é -1
if (!variable_instance_exists(id, "meu_tempo"))
{
    var _nome_camada = layer_get_name(layer);
    meu_tempo = (_nome_camada == "decoracao_passado") ? "passado" : "presente";
}

// 2. Só DEPOIS altera a profundidade
depth = -y;

sprite_index = choose(spr_arvore1, spr_arvore2, spr_arvore3, spr_arvore4);