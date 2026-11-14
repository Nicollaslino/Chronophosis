if (!variable_instance_exists(id, "max_opcoes")) {
    opcoes = ["Jogar", "Configuracoes", "Sair"]; 
    index_selecionado = 0;
    max_opcoes = array_length(opcoes);
}

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var cx = display_get_gui_width() / 2;
var cy = display_get_gui_height() / 2;
var espacamento = 60; 


//titulo
draw_set_font(fnt_titulo); 

var texto_titulo = "Echoes\nAs Ruinas do Tempo"; 

// Sombra do título
draw_set_color(c_black);
draw_text(cx + 3, (cy - 180) + 3, texto_titulo);

// Título principal
draw_set_color(c_white);
draw_text(cx, cy - 180, texto_titulo);


//desenhar as opções do menu
draw_set_font(fnt_menu);

for (var i = 0; i < max_opcoes; i++) {
    var cor = c_white;
    
    //opção atual = aqua
    if (i == index_selecionado) {
        cor = c_aqua;
    }
    
    //desenha a sombra da opção
    draw_set_color(c_black);
    draw_text(cx + 2, (cy + (i * espacamento)) + 2, opcoes[i]);
    
    //desenha a opção principal
    draw_set_color(cor);
    draw_text(cx, cy + (i * espacamento), opcoes[i]);
}

//reseta a cor padrão do GameMaker
draw_set_color(c_white); 
