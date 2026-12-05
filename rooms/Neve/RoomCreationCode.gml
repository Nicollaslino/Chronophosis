var _n = neve_monta(tl_neve, 10, 9, 14, 70, 5, 9, 8, 1);
neve_colisores(_n);

var _p = instance_create_depth(_n.ent_x, _n.ent_y - 48, 0, obj_player);

// camera seguindo o jogador
view_enabled    = true;
view_visible[0] = true;
view_wport[0]   = 1366;
view_hport[0]   = 768;
var _cam = camera_create_view(0, 0, 384, 216, 0, obj_player, -1, -1, 192, 108);
view_set_camera(0, _cam);

// chefes
instance_create_depth(600, 450, 0, obj_golem, { tipo: "pedra" });
instance_create_depth(1000, 450, 0, obj_golem, { tipo: "gelo" });

baus_cria("neve");