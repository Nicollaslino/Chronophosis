global.col_passado  = [];
global.col_presente = [];
with (obj_colisao_passado)  array_push(global.col_passado,  [bbox_left, bbox_top, bbox_right, bbox_bottom]);
with (obj_colisao_presente) array_push(global.col_presente, [bbox_left, bbox_top, bbox_right, bbox_bottom]);

global.no_passado = false;
global.aviso_tempo_timer = 0;

// 1. Se a sala usar Pastas (como na Cena1)
var _camadas_presente = ["base", "ponte", "Assets_1", "chao", "agua", "fundo", "efeitos_agua", "Tiles_Presente"];
var _camadas_passado  = ["base_passado", "chao_passado", "agua_passado", "fundo_passado", "efeitos_agua_passado", "Tiles_Passado"];

// 2. Se a sala usar Camadas soltas (como na Cena2)
var _camadas_presente = ["base", "ponte", "Assets_1", "chao", "agua", "fundo", "efeitos_agua"];
var _camadas_passado  = ["base_passado", "chao_passado", "agua_passado", "fundo_passado", "efeitos_agua_passado"];

for (var i = 0; i < array_length(_camadas_presente); i++)
{
    var _id_pres = layer_get_id(_camadas_presente[i]);
    if (layer_exists(_id_pres)) layer_set_visible(_id_pres, true);
}

for (var i = 0; i < array_length(_camadas_passado); i++)
{
    var _id_pass = layer_get_id(_camadas_passado[i]);
    if (layer_exists(_id_pass)) layer_set_visible(_id_pass, false);
}

// 3. Desativa inimigos, decorações e colisões do passado
with (obj_inimigo_pai)
{
    if (!variable_instance_exists(id, "meu_tempo"))
    {
        meu_tempo = "presente";
    }

    if (meu_tempo == "passado")
    {
        instance_deactivate_object(id);
    }
}
with (obj_inimigo_pai)
{
    visible = (meu_tempo == "presente");
}
var _lay_dec_pass = layer_get_id("decoracao_passado");
var _lay_inst_2 = layer_get_id("Instances_2");
if (layer_exists(_lay_inst_2)) instance_activate_layer(_lay_inst_2);

with (obj_decoracao_pai)
{
    if (!variable_instance_exists(id, "meu_tempo"))
    {
        meu_tempo = (layer == _lay_dec_pass || layer == _lay_inst_2) ? "passado" : "presente";
    }
    if (meu_tempo == "passado") instance_deactivate_object(id);
}

instance_deactivate_object(obj_colisao_passado);
instance_activate_object(obj_colisao_presente);
