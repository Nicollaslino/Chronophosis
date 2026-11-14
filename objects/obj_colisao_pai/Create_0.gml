// Detecta sozinho se foi colocado na camada do passado na Room
var _nome_camada = layer_get_name(layer);

if (_nome_camada == "colisoes_passado")
{
    meu_tempo = "passado";
}
else
{
    meu_tempo = "presente";
}
if (!variable_instance_exists(id, "meu_tempo"))
{
    meu_tempo = (layer_get_name(layer) == "colisoes_passado") ? "passado" : "presente";
}
