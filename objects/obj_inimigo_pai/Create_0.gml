meu_tempo = "presente";

var _nome_camada = layer_get_name(layer);

if (_nome_camada == "inimigos_passado")
{
    meu_tempo = "passado";
}
else
{
    meu_tempo = "presente";
}


dano = noone
dano_valor = 1;

xscale = 1;
dead = false;
is_hurt = false;

//poise atual
poise = poise_max;

lida_dano = function(_dano = 1, _poise = 1)
{
	//Tirando a vida
	vida -= _dano;
	
	//Diminuindo o poise
	poise = max(poise - _poise, 0);
	
	//Minha condição para mudar de estado
	//O inimigo só vai para o estado de hurt se o meu poise foi zerado
	if(poise <= 0 or estado_atual != estado_attack)
	{
	   //Vou para o estado de hurt
	   troca_estado(estado_hurt);
	}
}
kb_x = 0;
kb_y = 0;


//Iniciando estado padrão em todos os inimigos
estado_idle = new estado()
estado_walk = new estado()
estado_attack = new estado()
estado_hurt = new estado()
estado_death = new estado()

//Iniciando o estado idle por padrão
inicia_estado(estado_idle);