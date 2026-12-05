// A passagem só fica aberta com o puzzle resolvido E no passado
var _no_passado = variable_global_exists("no_passado") && global.no_passado;
aberta = global.cristais_resolvido && _no_passado;

// ---- AVISO ao chegar perto da porta ----
if (dica_cd > 0) dica_cd--;
var _perto_porta = instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) <= 64;
if (_perto_porta && !perto_antes && dica_cd <= 0 && !menu_aberto() && !aberta)
{
    dica_cd = game_get_speed(gamespeed_fps) * 6;
    if (!global.cristais_resolvido) mostra_msg("Porta selada. Ative os 3 cristais com [F], na ordem mostrada no passado ([E]).");
    else                            mostra_msg("Os cristais estao ativos! Aperte [E] para ir ao PASSADO e atravesse a porta.");
}
perto_antes = _perto_porta;

if (aberta)
{
    if (instance_exists(colisor)) instance_destroy(colisor);
}
else if (!instance_exists(colisor))
{
    // voltou para o presente: a porta fecha de novo
    colisor = instance_create_depth(x, y, depth, obj_colisao_porta);
}

// Só permite entrar se a passagem estiver aberta
if (!aberta || usada || destino == noone || menu_aberto())
{
    exit;
}

// Verifica se o jogador está na passagem
if (instance_exists(obj_player) && obj_player.vida > 0
    && point_in_rectangle(
        obj_player.x,
        obj_player.y,
        x - 16,
        y - 20,
        x + 16,
        y + 22
    ))
{
    usada = true;

    global.entrada_room = destino;
    global.entrada_x = dest_x;
    global.entrada_y = dest_y;

    room_goto(destino);
}