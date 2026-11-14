// Pega a câmera ativa na viewport
var _camera = view_camera[0];

// Pega a posição exata e o tamanho da câmera na fase
var _cam_x = camera_get_view_x(_camera);
var _cam_y = camera_get_view_y(_camera);
var _cam_w = camera_get_view_width(_camera);
var _cam_h = camera_get_view_height(_camera);

// Configura o visual do flash
draw_set_alpha(flash_alpha);
draw_set_color(c_white);

// Desenha o retângulo cobrindo 100% da visão do jogador
draw_rectangle(_cam_x, _cam_y, _cam_x + _cam_w, _cam_y + _cam_h, false);

// Reseta o alpha para não bugar o resto do jogo
draw_set_alpha(1.0);
