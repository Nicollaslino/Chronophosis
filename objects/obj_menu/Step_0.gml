

//teclas pressionadas no teclado
var cima = keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
var baixo = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"));
var confirmar = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);

//altera o índice da seleção baseado nos botões apertados
index_selecionado += baixo - cima;

//garante que o índice fique dentro da lista de opções
if (index_selecionado < 0) {
    index_selecionado = max_opcoes - 1;
}
if (index_selecionado >= max_opcoes) { 
    index_selecionado = 0;
}

//ação ao apertar "Enter" ou "Espaço"
if (confirmar) {
    switch (index_selecionado) {
        case 0: // Jogar
            room_goto(Cena1);
            break;
            
        case 1: //Configuracoes
            // 
            break;
            
        case 2: //Sair
            game_end(); //Fecha o jogo
            break;
    }
}
