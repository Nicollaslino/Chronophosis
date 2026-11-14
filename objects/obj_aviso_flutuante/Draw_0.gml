draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Fundo preto pequeno
draw_set_alpha(0.8);
draw_set_color(c_black);
draw_rectangle(x - 110, y - 14, x + 110, y + 14, false);

// Texto amarelo bem na cabeça do jogador
draw_set_alpha(1);
draw_set_color(c_yellow);
draw_text(x, y, "Nao e possivel viajar aqui!");

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
