// Detecta a epoca pela camada
meu_tempo = "presente";

if (layer_exists(layer))
{
    var _nome_camada = layer_get_name(layer);

    if (_nome_camada == "colisoes_passado")
    {
        meu_tempo = "passado";
    }
}