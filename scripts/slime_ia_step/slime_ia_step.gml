
function slime_mapa_calcula()
{
    var _larg = global.caverna_larg;
    var _alt  = global.caverna_alt;
    var _pass = global.caverna_passagens;
    var _tot  = _larg * _alt;

    global.slime_mapa       = array_create(_tot, false);
    global.slime_campo      = array_create(_tot, 9999);
    global.slime_fila       = array_create(_tot, 0);
    global.slime_fila_n     = 0;
    global.slime_campo_cel  = -1;
    global.slime_campo_raio = 24;   // alcance da busca, em células

    for (var _l = 1; _l < _alt; _l++)
    {
        for (var _c = 1; _c < _larg; _c++)
        {
            var _i = _l * _larg + _c;

            global.slime_mapa[_i] = _pass[_i]
                                 && _pass[_i - 1]
                                 && _pass[_i - _larg]
                                 && _pass[_i - _larg - 1];
        }
    }
}


// Recalcula o campo de distâncias só quando o jogador troca de célula.
// Retorna false se não for possível usar o campo agora.
function slime_campo_atualiza()
{
    if (!variable_global_exists("slime_mapa")) return false;
    if (!instance_exists(obj_player)) return false;

    var _larg = global.caverna_larg;
    var _alt  = global.caverna_alt;

    var _pc = floor(obj_player.x / 16) - global.caverna_x0;
    var _pl = floor(obj_player.y / 16) - global.caverna_y0;

    if (_pc < 0 || _pc >= _larg || _pl < 0 || _pl >= _alt) return false;

    var _cel = _pl * _larg + _pc;

    // Já está atualizado para esta célula do jogador
    if (global.slime_campo_cel == _cel) return true;
    global.slime_campo_cel = _cel;

    // Limpa só as células usadas na busca anterior (não o array todo)
    for (var _i = 0; _i < global.slime_fila_n; _i++)
        global.slime_campo[global.slime_fila[_i]] = 9999;

    var _dx = [1, -1, 0, 0];
    var _dy = [0, 0, 1, -1];

    var _ini = 0;
    var _fim = 0;

    global.slime_fila[_fim++] = _cel;
    global.slime_campo[_cel]  = 0;

    while (_ini < _fim)
    {
        var _a = global.slime_fila[_ini++];
        var _d = global.slime_campo[_a];

        if (_d >= global.slime_campo_raio) continue;

        var _c = _a mod _larg;
        var _l = _a div _larg;

        for (var _k = 0; _k < 4; _k++)
        {
            var _nc = _c + _dx[_k];
            var _nl = _l + _dy[_k];

            if (_nc < 0 || _nc >= _larg || _nl < 0 || _nl >= _alt) continue;

            var _n = _nl * _larg + _nc;

            if (global.slime_campo[_n] != 9999) continue;
            if (!global.slime_mapa[_n]) continue;

            global.slime_campo[_n] = _d + 1;
            global.slime_fila[_fim++] = _n;
        }
    }

    global.slime_fila_n = _fim;
    return true;
}


// Chamar no Create_0 de cada slime (depois dos sprites definidos).
function slime_ia_init()
{
    slime_atacando         = false;
    slime_acertou          = false;
    slime_timer_ataque     = 0;
    slime_intervalo_ataque = 45;   // cooldown entre ataques (frames)
    slime_alcance_ataque   = 28;   // distância (px) para começar o ataque

    slime_saltando     = false;
    slime_timer_salto  = 0;
    slime_duracao_salto = 18;
    slime_inicio_x  = x;
    slime_inicio_y  = y;
    slime_destino_x = x;
    slime_destino_y = y;
}


// Chamar no Step_0 de cada slime (no lugar de slime_comportamento()).
function slime_ia_step()
{
    if (dead) return;

    // Atordoado/congelado: cancela salto e ataque em andamento
    if (is_hurt || congelado > 0)
    {
        slime_saltando = false;

        if (slime_atacando)
        {
            slime_atacando = false;
            sprite_index = slime_sprite_normal;
            image_index = 0;
        }
        return;
    }

    // Continua o salto atual
    if (slime_saltando)
    {
        slime_timer_salto--;

        var _p = clamp(1 - slime_timer_salto / slime_duracao_salto, 0, 1);
        x = lerp(slime_inicio_x, slime_destino_x, _p);
        y = lerp(slime_inicio_y, slime_destino_y, _p);

        if (slime_timer_salto <= 0)
        {
            x = slime_destino_x;
            y = slime_destino_y;
            slime_saltando = false;
        }
        return;
    }

    if (!instance_exists(obj_player) || obj_player.vida <= 0) return;

    if (slime_timer_ataque > 0) slime_timer_ataque--;

    var _dist = point_distance(x + 32, y + 32, obj_player.x, obj_player.y);

    // ---------------- ATAQUE (com animação) ----------------
    if (slime_atacando)
    {
        // Golpe acontece na metade da animação
        if (!slime_acertou && image_index >= image_number * 0.5)
        {
            slime_acertou = true;

            if (_dist <= slime_alcance_ataque + 8)
            {
                var _sx = x + 32;
                var _sy = y + 32;
                var _dano = slime_dano;

                with (obj_player)
                {
                    lida_dano(_dano, 1, _sx, _sy);
                }
            }
        }

        // Fim da animação: volta ao normal e entra em cooldown
        if (image_index >= image_number - 1)
        {
            slime_atacando = false;
            sprite_index = slime_sprite_normal;
            image_index = 0;
            slime_timer_ataque = slime_intervalo_ataque;
        }
        return;
    }

    if (_dist <= slime_alcance_ataque)
    {
        if (slime_timer_ataque <= 0)
        {
            slime_atacando = true;
            slime_acertou  = false;
            sprite_index   = slime_sprite_ataque;
            image_index    = 0;
            image_speed    = 1;
        }
        return;   // perto do jogador: não pula por cima dele
    }

    // ---------------- PERSEGUIÇÃO ----------------
    if (_dist > visao) return;
    if (!slime_campo_atualiza()) return;

    var _larg = global.caverna_larg;
    var _alt  = global.caverna_alt;

    var _c = floor((x + 32) / 16) - global.caverna_x0;
    var _l = floor((y + 32) / 16) - global.caverna_y0;

    if (_c < 0 || _c >= _larg || _l < 0 || _l >= _alt) return;

    var _d_atual = global.slime_campo[_l * _larg + _c];
    if (_d_atual == 9999 || _d_atual == 0) return;

    var _dxs = [1, -1, 0, 0];
    var _dys = [0, 0, 1, -1];

    var _melhor   = -1;
    var _melhor_d = _d_atual;

    for (var _k = 0; _k < 4; _k++)
    {
        var _nc = _c + _dxs[_k];
        var _nl = _l + _dys[_k];

        if (_nc < 0 || _nc >= _larg || _nl < 0 || _nl >= _alt) continue;

        var _nd = global.slime_campo[_nl * _larg + _nc];

        if (_nd < _melhor_d)
        {
            _melhor_d = _nd;
            _melhor = _k;
        }
    }

    if (_melhor == -1) return;

    slime_inicio_x  = x;
    slime_inicio_y  = y;
    slime_destino_x = x + _dxs[_melhor] * 16;
    slime_destino_y = y + _dys[_melhor] * 16;

    slime_timer_salto = slime_duracao_salto;
    slime_saltando = true;
}

function slime_posicao_valida(_x, _y)
{
    var _larg = global.caverna_larg;
    var _alt = global.caverna_alt;

    var _col_ini = floor(_x / 16) - global.caverna_x0;
    var _col_fim = floor((_x + 63) / 16) - global.caverna_x0;

    var _lin_ini = floor(_y / 16) - global.caverna_y0;
    var _lin_fim = floor((_y + 63) / 16) - global.caverna_y0;

    for (var _l = _lin_ini; _l <= _lin_fim; _l++)
    {
        for (var _c = _col_ini; _c <= _col_fim; _c++)
        {
            if (_c < 0 || _c >= _larg || _l < 0 || _l >= _alt)
                return false;

            if (!global.slime_mapa[_l * _larg + _c])
                return false;
        }
    }

    return true;
}
