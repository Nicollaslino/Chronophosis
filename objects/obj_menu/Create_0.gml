tela = 0;

// modo de tela lembrado entre as sessões (0 = janela, 1 = sem bordas)
modo_tela = carrega_modo_tela();
aplica_modo_tela(modo_tela);

// existe jogo salvo?
tem_save_arq = tem_save();

// menu principal
opcoes     = ["Continuar", "Novo Jogo", "Opcoes", "Sair"];
max_opcoes = array_length(opcoes);
index_selecionado = tem_save_arq ? 0 : 1;   // sem save, já começa em "Novo Jogo"

// submenu Opções
index_cfg = 0;       // 0 = Controles, 1 = Tela, 2 = Voltar

// confirmação de "Novo Jogo" (0 = Sim, 1 = Não)
index_conf = 1;

// novo jogo = zera XP, habilidades e inventário (usado pelo obj_player)
global.rpg_reiniciar = true;
global.save_pendente = undefined;

//lista de controles: ["tecla", "o que faz"]. Tecla vazia = título de seção.
controles = [
    ["", "MOVIMENTO"],
    ["W A S D  ou  Setas",  "Andar"],
    ["", "COMBATE"],
    ["Espaco  ou  J",       "Atacar (espada ou arco)"],
    ["1",                   "Magia de fogo (precisa do grimorio)"],
    ["2",                   "Magia de gelo (precisa do grimorio)"],
    ["Z",                   "Usar pocao de cura"],
    ["Q",                   "Cura (habilidade da arvore)"],
    ["", "TEMPO"],
    ["E",                   "Viajar entre passado e presente"],
    ["", "PERSONAGEM"],
    ["I",                   "Inventario"],
    ["K",                   "Arvore de habilidades"],
    ["", "INTERACAO"],
    ["F",                   "Interagir (falar, abrir bau, acender fogueira)"],
    ["Enter  ou  F",        "Avancar dialogos"],
    ["Setas / W S + Enter", "Navegar e confirmar nos menus"],
    ["Esc",                 "Fechar menus"]
];
random_set_seed(2026);       // mesmo desenho sempre (troque o número para mudar a disposição)
relogios = [];

// tons de azul usados nos relógios
var _tons = [
    make_color_rgb(25, 60, 150),
    make_color_rgb(40, 100, 200),
    make_color_rgb(70, 150, 235),
    make_color_rgb(110, 195, 255),
    make_color_rgb(15, 45, 110),
    make_color_rgb(0, 130, 190)
];

// relógio grande atrás do título
array_push(relogios, { fx: 0.5, fy: 0.30, r: 250, cor: _tons[3], alpha: 0.16, vel: 9, fase: 20, flut: 0 });

// [quantidade, raio mínimo, raio máximo, transparência base]
var _grupos = [
    [3, 130, 210, 0.10],   // grandes
    [6,  65, 115, 0.16],   // médios
    [8,  24,  55, 0.26]    // pequenos
];

for (var g = 0; g < array_length(_grupos); g++)
{
    repeat (_grupos[g][0])
    {
        array_push(relogios, {
            fx:    random_range(0.04, 0.96),
            fy:    random_range(0.05, 0.95),
            r:     random_range(_grupos[g][1], _grupos[g][2]),
            cor:   _tons[irandom(array_length(_tons) - 1)],
            alpha: _grupos[g][3] + random(0.10),
            vel:   choose(-1, 1) * random_range(6, 28),   // graus por segundo (ponteiro dos minutos)
            fase:  random(360),
            flut:  random(360)
        });
    }
}

randomize();