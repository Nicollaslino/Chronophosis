// os sprites tem quadros vazios no final, por isso a quantidade e fixa aqui
var _spr = spr_skeleton_idle;
var _q   = (anim_t div 8) mod 8;

switch (anim)
{
    case "walk":   _spr = spr_skeleton_walk;         _q = (anim_t div 6) mod 10;     break;
    case "attack": _spr = spr_skeleton_attack_sword; _q = floor(prog * 10);          break;
    case "hurt":   _spr = spr_skeleton_hurt;         _q = min(anim_t div 3, 4);      break;
    case "death":  _spr = spr_skeleton_death;        _q = min(anim_t div 7, 12);     break;
}

var _cor = is_hurt ? c_red : image_blend;
draw_sprite_ext(_spr, _q, x, y, lado, 1, 0, _cor, 1);

// arco enquanto atira
if (anim == "shoot" && !dead)
{
    var _bx = x + lado * 10;
    var _by = y - 16;
    var _puxa = 6 * min(prog / 0.6, 1);

    draw_set_color(make_color_rgb(140, 90, 45));
    draw_line_width(_bx, _by - 11, _bx + lado * 5, _by, 2);
    draw_line_width(_bx + lado * 5, _by, _bx, _by + 11, 2);
    draw_set_color(c_white);
    draw_line(_bx, _by - 11, _bx - lado * _puxa, _by);
    draw_line(_bx - lado * _puxa, _by, _bx, _by + 11);
}
draw_set_color(c_white);
