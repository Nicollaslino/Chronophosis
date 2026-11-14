valor = 0;

shake_pos = function()
{
    if (valor <= 0) 
    {
        // Se o tremor acabou, garante que a tela volte para a posição original (0, 0)
        view_set_xport(0, 0);
        view_set_yport(0, 0);
        return;
    }

    // Gera o tremor aleatório
    var _x_shake = random_range(-valor, valor);
    var _y_shake = random_range(-valor, valor);
    
    // Move a janela do jogo direto na tela do jogador
    view_set_xport(0, _x_shake);
    view_set_yport(0, _y_shake);
    
    // Diminui o valor gradualmente
    valor = lerp(valor, 0, 0.2);
    if (valor <= 0.1) valor = 0;
}
