// 1. Primeiro descobre a camada enquanto ela ainda não é -1
if (!variable_instance_exists(id, "meu_tempo"))
{
    var _nome_camada = layer_get_name(layer);
    meu_tempo = (_nome_camada == "decoracao_passado") ? "passado" : "presente";
}

// 2. Só DEPOIS altera a profundidade
depth = -y;

if (string(layer_get_name(layer)) == "decoracao_passado")
{
    meu_tempo = "passado";
}
else
{
    meu_tempo = "presente";
}

depth = -y;
