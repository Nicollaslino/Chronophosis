draw_self();
if (instance_exists(obj_player) && !instance_exists(obj_dialogo)
    && point_distance(x, y, obj_player.x, obj_player.y) < alcance)
{
    draw_set_halign(fa_center);
    draw_text(x, bbox_top - 14, "!");
    draw_set_halign(fa_left);
}