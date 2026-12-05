global.tempo_atual = "presente";
layer_set_visible("Instances_Passado", false);
instance_deactivate_layer("Instances_Passado");

if (room == Cena1)
{
    var _d = instance_create_depth(0, 0, -10000, obj_dialogo);
    _d.linhas = ["Onde estou?", "Esse lugar... parece familiar."];
    _d.nome   = "";
}
