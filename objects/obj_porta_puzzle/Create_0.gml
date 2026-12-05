aberta = false;

largura = 48;
altura = 48;

// Cria o bloqueio invisível da passagem
colisor = instance_create_depth(
    x,
    y,
    depth,
    obj_colisao_porta
);