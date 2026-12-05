var _cam = view_camera[0];
var _vx  = camera_get_view_x(_cam);
var _vy  = camera_get_view_y(_cam);
var _vw  = camera_get_view_width(_cam);

repeat (3) part_particles_create(sistema, _vx + random(_vw), _vy - 8, floco, 1);