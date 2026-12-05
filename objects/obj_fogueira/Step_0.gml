depth = -y;

// confere sempre: as versoes "passado" e "presente" da mesma fogueira ficam sincronizadas
if (!usada) usada = usado_existe(chave);

// DEBUG (apague depois): aperte F perto da fogueira e olhe a janela Output.
//   sem nenhuma linha = o Step não roda (objeto sem evento / desativado)
//   perto=0 = chegue mais perto ou aumente o raio
if (keyboard_check_pressed(ord("F")))
{
    show_debug_message("F fogueira | perto=" + string(jogador_perto(x, y)) + " | usada=" + string(usada) + " | menu=" + string(menu_aberto()));
}

if (usada || menu_aberto()) exit;

if (jogador_perto(x, y) && keyboard_check_pressed(ord("F")))
{
    if (obj_player.vida >= obj_player.max_vida)
    {
        mostra_msg("Sua vida esta cheia. Volte quando precisar.");   // não gasta o único uso
    }
    else
    {
        usada = true;
        usado_marca(chave);

        obj_player.vida = obj_player.max_vida;
        global.mana     = global.mana_max;      // (apague esta linha se não quiser recuperar a mana)

        // ponto de retorno
        global.checkpoint_room = room;
        global.checkpoint_x    = obj_player.x;
        global.checkpoint_y    = obj_player.y;
        salva_jogo();
        mostra_msg("Fogueira acesa: vida restaurada. Jogo salvo.");
        mostra_msg("Fogueira acesa: vida restaurada e ponto de retorno salvo.");
    }
}
