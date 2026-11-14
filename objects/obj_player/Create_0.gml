invencivel_timer = 0; // Tempo de proteção após levar um golpe
max_vida = 5;
vida = max_vida;

poise_max = +5
poise = poise_max

meu_dano = noone
dano_poise = 6;
imageindex = 0;

//Iniciar estado idle
estado_idle = new estado();

//Iniciar estado walk
estado_walk = new estado();

//Iniciar estado walk
estado_walk = new estado();

//Iniciar estado attack
estado_attack = new estado();

estado_hit    = new estado();

estado_death = new estado();

lida_dano = function(_dano = 1, _poise = 1)
{
    // Se ainda estiver invencível pelo golpe anterior ou já morto, ignora o dano
    if (invencivel_timer > 0 || vida <= 0) return;

    // Ativa o frame de invencibilidade
    invencivel_timer = 60;

    vida -= _dano;
    poise = max(poise - _poise, 0);
    
    if (vida <= 0)
    {
        troca_estado(estado_death);
        return;
    }

    if (poise <= 0 || estado_atual != estado_attack)
    {
        troca_estado(estado_hit);
    }
}


#region estado_idle

estado_idle.inicia = function()
{
	
	var _sprite = define_sprite(dir, spr_player_idle_side, spr_player_idle_front, spr_player_idle_back);
	
	sprite_index = _sprite;
	
	//Animação começa do 1º frame
	image_index = 0;
}

estado_idle.roda = function()
{
	// Garante que o espelhamento do idle na ultima direção olhada
	if (dir == 2) {
		image_xscale = -1;
	} else {
		image_xscale = 1;
	}

	if (up xor down or left xor right)
	{
		troca_estado(estado_walk);
	}
	
	
    if (attack)
    {
        velh = 0; // Força a parada imediata
        velv = 0;
        troca_estado(estado_attack);
    }
	
	if (keyboard_check_released(ord("H")))
	{
		troca_estado(estado_hit);
	}
}

#endregion

#region estado_walk
estado_walk.inicia = function()
{
    // Primeiro calcula as velocidades baseadas nas teclas
    velv = (down - up) * velocidade;
    velh = (right - left) * velocidade;

    // Depois calcula a direção correta
    if (velh != 0 || velv != 0) {
        dir = (point_direction(0, 0, velh, velv) div 90);
    }
  
    sprite_index = define_sprite(dir, spr_player_walk_side, spr_player_walk_front, spr_player_walk_back);
    image_index  = 0;
}

estado_walk.roda = function()
{
     //Atualiza as velocidades
     velv = (down - up) * velocidade;
     velh = (right - left) * velocidade;
     
     //Se o jogador está se movendo, atualiza a direção
     if (velh != 0 || velv != 0)
     {
          dir = (point_direction(0, 0, velh, velv) div 90); 
     }
     
     // Aplica o espelhamento correto baseado na direção (0 = Direita, 2 = Esquerda)
     if (dir == 2) 
     {
          image_xscale = -1; // Inverte para a esquerda
     } 
     else 
     {
          image_xscale = 1;  // Normal para Direita, Cima e Baixo
     }
     
     // Define o sprite
     sprite_index = define_sprite(dir, spr_player_walk_side, spr_player_walk_front, spr_player_walk_back);
	
     // Se parou de mover, volta para o IDLE
     if (velh == 0 && velv == 0)
     {
         troca_estado(estado_idle); 
     }
	 
	 //Indo para o estado de ataque
     if (attack)
    {
       velh = 0; // Evita que ele deslize um frame para frente
       velv = 0;
       troca_estado(estado_attack);
    }

}
 
#endregion

#region estado_attack
estado_attack.inicia = function()
{
    velh = 0;
    velv = 0;
    
    sprite_index = define_sprite(dir, spr_player_attack_side, spr_player_attack_front, spr_player_attack_back);
    image_index = 0;
    image_speed = 1;
    
    // Calcula a posição 20 pixels a frente da direção que o player está olhando
    var _angulo = dir * 90;
    var _x = x + lengthdir_x(20, _angulo);
    var _y = y + lengthdir_y(20, _angulo);
   
    meu_dano = instance_create_depth(_x, _y, depth, obj_dano_player);
    meu_dano.dano_poise = dano_poise;
    
    // Gira a hitbox do dano na direção do ataque
    meu_dano.image_angle = _angulo;
}

estado_attack.roda = function()
{
   // Garante o fim do ataque assim que passar do último frame
   if (image_index + image_speed >= image_number)
   {
	   troca_estado(estado_idle);   
   }
}
estado_attack.finaliza = function()
{
   //Encerro meu dano
   instance_destroy(meu_dano);
	
}

#endregion

estado_hit.inicia = function()
{
    sprite_index = define_sprite(dir, spr_player_hit_side, spr_player_hit_side, spr_player_hit_back);
    image_index = 0;
    image_speed = 1;
    velh = 0;
    velv = 0;
    timer_hit = 15; //Garante que o atordoamento dure no máximo 15 frames
    
    if (instance_exists(obj_screenshake)) obj_screenshake.valor += 20;
}

estado_hit.roda = function()
{
    timer_hit--;
    
    //Sai do estado se a animação acabar ou se o timer zerar
    if (image_index + image_speed >= image_number || timer_hit <= 0)
    {
        troca_estado(estado_idle);
    }
}

estado_death.inicia = function()
{
    sprite_index = spr_player_death;
    image_index = 0;
    image_speed = 1;
    velh = 0; // Garante que ele não deslize morto
    velv = 0;
}

estado_death.roda = function()
{
    // Quando chegar no último frame, congela a animação nele
    if (image_index + image_speed >= image_number)
    {
        image_index = image_number - 1;
        image_speed = 0;
    }
}


//Iniciar variáveis
#region iniciando as variáveis

//Controles
up = noone;
down = noone;
left = noone;
right = noone;
attack = noone;

//Variáveis de movimento
//Começa parado
velh = 0;
velv = 0;

//Velocidade do jogador
velocidade = 3;

//Controlar a direção em que o jogador está olhando
dir = 0;

#endregion
//Inicia máquina de estado
inicia_estado(estado_idle);