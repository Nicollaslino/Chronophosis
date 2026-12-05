var _fps = game_get_speed(gamespeed_fps);

// chefe nao e empurrado
kb_x = 0;
kb_y = 0;

event_inherited();   // queimadura, gelo, morte e XP

if (menu_aberto()) exit;

if (dead)
{
    altura = 0;
    t_morte++;
    quadro = (t_morte < 40) ? q_pouso : q_dormir;
    exit;
}

// gelo nao pode travar o chefe por muito tempo
congelado = min(congelado, 30);
if (congelado > 0) exit;

if (!instance_exists(obj_player) || obj_player.vida <= 0) exit;

var _px = (obj_player.bbox_left + obj_player.bbox_right) / 2;
var _py = (obj_player.bbox_top + obj_player.bbox_bottom) / 2;
var _cy = y - 24;                       // meio do corpo
var _dist = point_distance(x, _cy, _px, _py);
var _vel = (resfriado > 0) ? 0.6 : 1.2;

t++;

switch (acao)
{
    case "dormir":
        quadro = q_dormir;
        if (_dist < 220) { acao = "seguir"; t = 0; }
    break;

    case "seguir":
        lado = (_px < x) ? -1 : 1;
        quadro = q_anda[(t div 12) mod 2];
        mp_potential_step_object(_px, _py + 24, _vel, obj_colisao_presente);

        if (pausa > 0) { pausa--; break; }

        if (_dist < 56)
        {
            acao = "golpe"; t = 0;
        }
        else if (tipo == "gelo" && _dist < 170 && abs(_py - _cy) < 36)
        {
            acao = "forte"; t = 0;
        }
        else if (tipo == "pedra" && _dist < 90 && random(1) < 0.03)
        {
            acao = "forte"; t = 0;
        }
        else if (_dist > 100 && random(1) < 0.012)
        {
            acao = "salto"; t = 0;
            ini_x = x;      ini_y = y;
            salto_x = _px;  salto_y = _py + 24;
        }
    break;

    case "golpe":
        quadro = (t < 30) ? q_prep : q_golpe;
        if (t == 30 && _dist < 64) with (obj_player) lida_dano(1, 1, other.x, other.y);
        if (t >= 55) { acao = "seguir"; t = 0; pausa = 45; }
    break;

    case "forte":
        if (t < 45)
        {
            quadro = q_forte_prep;
        }
        else
        {
            quadro = q_forte;
            if (t == 45)
            {
                var _acertou = false;
                if (tipo == "pedra") _acertou = (_dist < 90);
                else _acertou = ((_px - x) * lado > 0 && abs(_px - x) < 180 && abs(_py - _cy) < 40);

                if (_acertou) with (obj_player) lida_dano(1.5, 1, other.x, other.y);
                if (instance_exists(obj_screenshake)) obj_screenshake.valor += 4;
            }
        }
        if (t >= 85) { acao = "seguir"; t = 0; pausa = 90; }
    break;

    case "salto":
        if (t <= 45)
        {
            quadro = q_salto;
            var _p = t / 45;
            var _nx = lerp(ini_x, salto_x, _p);
            var _ny = lerp(ini_y, salto_y, _p);
            if (!place_meeting(_nx, _ny, obj_colisao_presente)) { x = _nx; y = _ny; }
            altura = sin(_p * pi) * 60;
        }
        else
        {
            quadro = q_pouso;
            altura = 0;
        }
        if (t == 45)
        {
            if (point_distance(x, y - 24, _px, _py) < 60) with (obj_player) lida_dano(1.5, 1, other.x, other.y);
            if (instance_exists(obj_screenshake)) obj_screenshake.valor += 5;
        }
        if (t >= 80) { acao = "seguir"; t = 0; pausa = 90; }
    break;
}

// parado quando esta descansando perto do jogador
if (acao == "seguir" && pausa > 0 && _dist < 56) quadro = q_parado[(t div 20) mod 2];
