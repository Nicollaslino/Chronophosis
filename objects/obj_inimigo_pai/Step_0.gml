depth = -y;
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
    if (!place_meeting(x + kb_x, y, obj_colisao_presente)) {
        x += kb_x;
    } else {
        kb_x = 0; // Bateu na parede/água, para o empurrão horizontal
    }
    
    // Movimento Vertical
    if (!place_meeting(x, y + kb_y, obj_colisao_presente)) {
        y += kb_y;
    } else {
        kb_y = 0; // Bateu na parede/água, para o empurrão vertical
    }
    
    kb_x = lerp(kb_x, 0, 0.15); 
    kb_y = lerp(kb_y, 0, 0.15);
    
    if (abs(kb_x) < 0.1) kb_x = 0;
    if (abs(kb_y) < 0.1) kb_y = 0;
} else {
    
    roda_estado(); 
}
