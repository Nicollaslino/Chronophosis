if (espera > 0) { espera--; exit; }

var _total = string_length(linhas[indice]);

if (texto_visivel < _total) texto_visivel += velocidade_texto;

// Enter ou F avança (NÃO usa Espaço, que é o ataque do jogador)
var _avanca = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("F"));

if (_avanca)
{
    if (texto_visivel < _total)
    {
        texto_visivel = _total;           // 1º toque: mostra a fala inteira
    }
    else
    {
        indice++;                         // 2º toque: próxima fala
        texto_visivel = 0;
        if (indice >= array_length(linhas)) instance_destroy();
    }
}
