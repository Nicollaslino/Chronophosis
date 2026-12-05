// valores usados pelos baus colocados a mao no editor
if (!variable_instance_exists(id, "loot"))      loot = "sorte";
if (!variable_instance_exists(id, "meu_tempo")) meu_tempo = "ambos";

if (variable_instance_exists(id, "num"))
    chave = room_get_name(room) + "_bau_" + meu_tempo + "_" + string(num);
else
    chave = room_get_name(room) + "_" + string(floor(x)) + "_" + string(floor(y));

aberto  = false;
checado = false;
na_epoca = true;
depth = -y;
