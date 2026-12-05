event_inherited();
inicia_estado(estado_idle);   // evita erro em lida_dano (estado_atual)
dead = false;
is_hurt = false;
timer_dano_player = 0;
intervalo_dano_player = 45; // 45 frames entre ataques
dano_player = 1;

slime_dano = 1.4;
slime_sprite_normal = sprite_index;
slime_sprite_ataque = spr_bslime_attack;
slime_timer_busca = 0;


if (!variable_instance_exists(id, "congelado"))
{
    congelado = 0;
}

// Alcance de detecção do jogador
visao = 160;
usa_comportamento_direto = true;



// Atributos do slime azul
max_vida = 10;
vida = max_vida;

poise_max = 25;
poise = poise_max;

visao = 160;
range = 24;

dano_valor = 3;
dano = noone;

xp_valor = 60;
couro_min = 1;
couro_max = 2;
couro_chance = 0.5;

resistencia_magica = 0.75;

sprite_idle = spr_bslime_idle;
sprite_walk = spr_bslime_walk;
sprite_attack = spr_bslime_attack;
sprite_hurt = spr_bslime_hurt;
sprite_death = spr_bslime_death;

sprite_index = sprite_idle;
image_alpha = 1;
visible = true;


slime_ia_init();   // inicializa variáveis da IA (função do script)

depth = -1000;