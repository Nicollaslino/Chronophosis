sistema = part_system_create();
part_system_depth(sistema, -15000);

floco = part_type_create();
part_type_shape(floco, pt_shape_disk);
part_type_size(floco, 0.03, 0.06, 0, 0);
part_type_color1(floco, c_white);
part_type_alpha2(floco, 0.9, 0.3);
part_type_speed(floco, 1.2, 2.2, 0, 0);
part_type_direction(floco, 250, 290, 0, 4);
part_type_life(floco, 360, 520);