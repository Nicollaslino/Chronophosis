//reduz a opacidade
flash_alpha -= flash_speed;

// Quando o flash sumir completamente, destrói o objeto 
if (flash_alpha <= 0) {
    instance_destroy();
}
