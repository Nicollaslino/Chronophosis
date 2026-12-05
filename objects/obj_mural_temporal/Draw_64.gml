if (interagido)
{
    // Fundo da caixa
    draw_set_alpha(0.9);
    draw_set_color(make_color_rgb(12, 14, 25));
    draw_rectangle(100, 330, 540, 455, false);

    // Borda
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(80, 145, 190));
    draw_rectangle(100, 330, 540, 455, true);

    // Título
    draw_set_color(make_color_rgb(100, 200, 255));
    draw_text(125, 350, "INSCRICOES ANCESTRAIS");

    // Texto
    draw_set_color(c_white);
    draw_text(125, 385, "O tempo nao e uma linha...");
    draw_text(125, 405, "E um ciclo que jamais deveria");
    draw_text(125, 425, "ter sido interrompido.");

    draw_set_color(c_white);
}