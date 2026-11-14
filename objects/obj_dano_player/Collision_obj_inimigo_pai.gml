if (!other.is_hurt && !other.dead) {
    other.vida -= 1;     
    other.is_hurt = true;  
    other.alarm[0] = 15; // Garante que o alarme resete o is_hurt depois de 15 frames
    
    if (instance_exists(obj_player)) {
        var _dir = point_direction(obj_player.x, obj_player.y, other.x, other.y);
        
        other.kb_x = lengthdir_x(6, _dir); 
        other.kb_y = lengthdir_y(6, _dir);
    }
}
