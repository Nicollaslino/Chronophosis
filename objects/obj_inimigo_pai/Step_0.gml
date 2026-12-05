if (menu_aberto()) exit;   // inimigos param com a tela aberta
if (!variable_instance_exists(id, "queimando"))
{
    queimando   = 0;      // tempo restante de queimadura
    queima_tick = 0;      // contagem até o próximo dano da queimadura
    congelado   = 0;      // tempo restante de congelamento (parado)
    resfriado   = 0;      // tempo restante de resfriamento (lento)
    lento_alt   = false;
    vida_ini    = vida;   // vida máxima: base do dano da queimadura
    fator_dano  = 1;      // multiplicador do dano que ESTE inimigo causa
}

var _fps = game_get_speed(gamespeed_fps);

// Queimadura (fogo nível 3): perde 8% da vida a cada 7 s e causa 50% menos dano
if (queimando > 0)
{
    queimando--;
    queima_tick--;
    if (queima_tick <= 0)
    {
        vida -= vida_ini * 0.08;
        queima_tick = _fps * 7;
    }
}
fator_dano = (queimando > 0) ? 0.5 : 1;

// Congelamento: fica parado
var _estava_congelado = (congelado > 0);
if (congelado > 0) congelado--;

if (congelado > 0)
{
    image_speed = 0;
    if (path_index != -1) path_speed = 0;
}
else if (_estava_congelado)
{
    image_speed = 1;
    if (path_index != -1) path_speed = 1.8;   // o urso anda por caminho
}

// Resfriamento: lento
if (resfriado > 0) resfriado--;

image_blend = (congelado > 0 || resfriado > 0) ? c_aqua : ((queimando > 0) ? c_orange : c_white);

depth = -y;

// Caverna: guarda o ultimo chao valido e, se o inimigo foi parar na area preta
// (knockback, empurrao de outro inimigo...), devolve ele para o chao mais proximo.
if (!dead && variable_global_exists("caverna_passagens"))
{
    var _salto = variable_instance_exists(id, "slime_saltando") && slime_saltando;
    if (inimigo_pos_valida(x, y))
    {
        ult_chao_x = x;
        ult_chao_y = y;
    }
    else if (!_salto)
    {
        var _p = chao_valido_perto(x, y);
        x = _p.x;
        y = _p.y;
        kb_x = 0;
        kb_y = 0;
    }
}
poise = min(poise_max, poise + poise_max * 0.001);

if (vida <= 0 && !dead) { 
    dead = true;      
    is_hurt = false;   
    
    hspeed = 0;
    vspeed = 0;
    speed = 0; 
    
    // Inicia o seu estado de morte
    estado = estado_death; 
    estado_death.inicia();
	image_speed = 1;
	
	var _xp = variable_instance_exists(id, "xp_valor") ? xp_valor : 18;
    global.xp += _xp;
	var _cmin    = variable_instance_exists(id, "couro_min")    ? couro_min    : 1;
    var _cmax    = variable_instance_exists(id, "couro_max")    ? couro_max    : 2;
    var _cchance = variable_instance_exists(id, "couro_chance") ? couro_chance : 0.7;

    if (random(1) < _cchance)
    {
        var _pos = chao_valido_perto(x, y);   // mesmo criterio do drop de flechas
        var _d = instance_create_depth(_pos.x, _pos.y, -_pos.y, obj_item_mundo);
        _d.item_id = "couro";
        _d.qtd     = irandom_range(_cmin, _cmax);
    }
    while (global.xp >= global.xp_prox)
    {
        global.xp -= global.xp_prox;
        global.nivel++;
        global.pontos++;
        global.xp_prox = round(global.xp_prox * 1.5);
        global.levelup_timer = 180;
    }

    exit;
}

if (dead) {
    hspeed = 0;
    vspeed = 0;
    speed = 0;

    exit; 
}

if (is_hurt) {
    // 1. Aplica o movimento do knockback checando colisão com a água
    // Movimento Horizontal
    if (!place_meeting(x + kb_x, y, obj_colisao_presente) && inimigo_pos_valida(x + kb_x, y)) {
        x += kb_x;
    } else {
        kb_x = 0; // Bateu na parede/água, para o empurrão horizontal
    }
    
    // Movimento Vertical
    if (!place_meeting(x, y + kb_y, obj_colisao_presente) && inimigo_pos_valida(x, y + kb_y)) {
        y += kb_y;
    } else {
        kb_y = 0; // Bateu na parede/água, para o empurrão vertical
    }
    
    kb_x = lerp(kb_x, 0, 0.15); 
    kb_y = lerp(kb_y, 0, 0.15);
    
    if (abs(kb_x) < 0.1) kb_x = 0;
    if (abs(kb_y) < 0.1) kb_y = 0;
} 
else if (congelado <= 0)
{
    if (resfriado > 0)
    {
        lento_alt = !lento_alt;
    if (!variable_instance_exists(id, "debug_maquina"))
	{
		
	}
        if (lento_alt)
		if (!usa_comportamento_direto)
	{
	    roda_estado();
	}                              // metade da velocidade
        if (path_index != -1) path_speed = min(path_speed, 0.9);   // urso (anda por caminho)
    }
    else
    {
		if (!variable_instance_exists(id, "debug_maquina"))
		{
		    
		}
       if (!usa_comportamento_direto)
		{
		   roda_estado();
		}
    }
}

