aberta = false;
largura = 48;
altura = 48;

colisor = instance_create_depth(x, y, depth, obj_colisao_porta);

// Configuração da transição
destino = CamaraTempo;
dest_x = 320;
dest_y = 360;
usada = false;
perto_antes = false;
dica_cd     = 0;
