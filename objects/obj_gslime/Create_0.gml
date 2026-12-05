// Atributos que o pai (obj_inimigo_pai) le no Create: precisam existir ANTES do event_inherited
max_vida = 10;
vida = max_vida;
poise_max = 25;

event_inherited();
inicia_estado(estado_idle);   // evita erro em lida_dano (estado_atual)

// Sprites
sprite_idle   = spr_gslime_idle;
sprite_walk   = spr_gslime_walk;
sprite_attack = spr_gslime_attack;
sprite_hurt   = spr_gslime_hurt;
sprite_death  = spr_gslime_death;

sprite_index = sprite_idle;
image_alpha = 1;
visible = true;

// Animacao de morte (o pai destroi a instancia no fim dela, em Other_7)
estado_death.inicia = function()
{
    sprite_index = sprite_death;
    image_index = 0;
    image_speed = 1;
};

// Dano do slime e sprites usados pela IA
dano_player = 1;
slime_dano = 1.4;
slime_sprite_normal = sprite_idle;
slime_sprite_ataque = sprite_attack;

if (!variable_instance_exists(id, "congelado"))
{
    congelado = 0;
}

// Atributos
visao = 160;
range = 24;
usa_comportamento_direto = true;
resistencia_magica = 0.85;

xp_valor = 140;        // slimes dao mais XP que os outros inimigos
couro_chance = 0;     // e nao dropam couro

slime_ia_init();   // inicializa as variaveis da IA (funcao do script)

depth = -1000;
