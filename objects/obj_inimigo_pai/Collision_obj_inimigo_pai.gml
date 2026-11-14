var _dir  = point_direction(other.x, other.y, x, y);

var _velh = lengthdir_x(1, _dir)
var _velv = lengthdir_y(1, _dir)

if(!place_meeting(x +_velh, y + _velv, obj_colisao_presente))
{
   x += _velh;
   y += _velv;
}
