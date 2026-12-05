// ===== CHEFE GOLEM (tipo = "pedra" ou "gelo") =====
if (!variable_instance_exists(id, "tipo")) tipo = "pedra";

// precisam existir ANTES do event_inherited
vida      = 30;  
poise_max = 999;
event_inherited();

usa_comportamento_direto = true;   // a IA fica no Step deste objeto
vida_max  = vida;
nome      = (tipo == "pedra") ? "GOLEM DE PEDRA" : "GOLEM DE GELO";
fraqueza  = (tipo == "pedra") ? "gelo" : "fogo";
elem_golpe = "";                   // preenchido pela magia que acertar

spr = (tipo == "pedra") ? spr_golem_pedra : spr_golem_gelo;

// origem nos pes e area de colisao so no corpo
var _w = sprite_get_width(spr);
var _h = sprite_get_height(spr);
sprite_set_offset(spr, _w / 2, _h);
sprite_set_bbox_mode(spr, bboxmode_manual);
sprite_set_bbox(spr, _w / 2 - 30, _h - 60, _w / 2 + 30, _h - 1);
sprite_index = -1;
mask_index   = spr;

// se nasceu dentro de uma montanha, procura um lugar livre
var _ox = x;
var _oy = y;
for (var r = 16; r < 400 && place_meeting(x, y, obj_colisao_presente); r += 16)
{
    for (var a = 0; a < 360; a += 45)
    {
        x = _ox + lengthdir_x(r, a);
        y = _oy + lengthdir_y(r, a);
        if (!place_meeting(x, y, obj_colisao_presente)) break;
    }
}

// quadros de cada pose (0 a 9)
if (tipo == "pedra")
{
    q_parado = [0, 1];  q_anda = [6, 2];  q_dormir = 8;
    q_prep   = 6;       q_golpe = 3;
    q_forte_prep = 4;   q_forte = 5;
    q_salto  = 7;       q_pouso = 9;
}
else
{
    q_parado = [0, 1];  q_anda = [2, 8];  q_dormir = 9;
    q_prep   = 4;       q_golpe = 5;
    q_forte_prep = 4;   q_forte = 6;      // sopro de gelo
    q_salto  = 3;       q_pouso = 7;
}

acao    = "dormir";
t       = 0;
quadro  = q_dormir;
lado    = 1;
pausa   = 60;
salto_x = x;  salto_y = y;
ini_x   = x;  ini_y   = y;
altura  = 0;

t_morte   = 0;
t_vitoria = 0;
vitoria   = false;

xp_valor     = 130;
couro_chance = 0;

lida_dano = function(_dano = 1, _poise = 1)
{
    var _mult = 1;
    if (elem_golpe == fraqueza)
    {
        _mult = 2.5;
        mostra_msg("Golpe super efetivo!");
    }
    elem_golpe = "";
    vida -= _dano * _mult;
    if (acao == "dormir") acao = "seguir";
};
