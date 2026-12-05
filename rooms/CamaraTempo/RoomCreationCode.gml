// Fogueira da sala secreta (antes de seguir para as Montanhas).
// Fica a esquerda de onde o jogador aparece (320, 360), longe do altar e dos pilares.
var _fx = 190;
var _fy = 380;

var _fog_pres = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
_fog_pres.meu_tempo = "presente";

var _fog_pass = instance_create_depth(_fx, _fy, -_fy, obj_fogueira);
_fog_pass.meu_tempo = "passado";
