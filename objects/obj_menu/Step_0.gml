var cima      = keyboard_check_pressed(vk_up)    || keyboard_check_pressed(ord("W"));
var baixo     = keyboard_check_pressed(vk_down)  || keyboard_check_pressed(ord("S"));
var esquerda  = keyboard_check_pressed(vk_left)  || keyboard_check_pressed(ord("A"));
var direita   = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"));
var confirmar = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
var voltar    = keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace);

switch (tela)
{
    // ================= MENU PRINCIPAL =================
    case 0:
        var _passo = baixo - cima;
        if (_passo != 0)
        {
            // anda na lista pulando "Continuar" quando não há save
            do
            {
                index_selecionado = (index_selecionado + _passo + max_opcoes) mod max_opcoes;
            }
            until (index_selecionado != 0 || tem_save_arq);
        }

        if (confirmar)
        {
            switch (index_selecionado)
            {
                case 0: // Continuar
                    var _save = carrega_save();
                    if (is_struct(_save))
                    {
                        var _sala = asset_get_index(_save.sala);
                        if (room_exists(_sala))
                        {
                            global.save_pendente = _save;
                            global.rpg_reiniciar = true;     // o jogador inicia do zero e aplica o save
                            room_goto(_sala);
                        }
                    }
                    else
                    {
                        tem_save_arq = false;                // arquivo sumiu ou está corrompido
                        index_selecionado = 1;
                    }
                    break;

                case 1: // Novo Jogo
                    if (tem_save_arq)
                    {
                        tela = 3;                            // pede confirmação
                        index_conf = 1;
                    }
                    else
                    {
                        global.rpg_reiniciar = true;
                        global.save_pendente = undefined;
                        room_goto(Cena1);
                    }
                    break;

                case 2: // Opções
                    tela = 1;
                    index_cfg = 0;
                    break;

                case 3: // Sair
                    game_end();
                    break;
            }
        }
        break;

    // ================= OPÇÕES =================
    case 1:
        index_cfg = (index_cfg + baixo - cima + 3) mod 3;

        if (voltar) tela = 0;

        if (index_cfg == 1 && (confirmar || esquerda || direita))
        {
            // alterna Janela <-> Sem bordas
            modo_tela = 1 - modo_tela;
            aplica_modo_tela(modo_tela, true);
        }
        else if (confirmar)
        {
            if (index_cfg == 0) tela = 2;       // Controles
            if (index_cfg == 2) tela = 0;       // Voltar
        }
        break;

    // ================= CONTROLES =================
    case 2:
        if (voltar || confirmar) tela = 1;
        break;

    // ================= CONFIRMAR NOVO JOGO =================
    case 3:
        if (esquerda || direita || cima || baixo) index_conf = 1 - index_conf;
        if (voltar) tela = 0;

        if (confirmar)
        {
            if (index_conf == 0)
            {
                apaga_save();
                tem_save_arq = false;
                global.rpg_reiniciar = true;
                global.save_pendente = undefined;
                room_goto(Cena1);
            }
            else
            {
                tela = 0;
            }
        }
        break;
}
