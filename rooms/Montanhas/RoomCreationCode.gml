// Arena de neve desenhada por codigo (nao usa tl_neve nem spr_neve_decor)
var _w = room_width;
var _h = room_height;
var _b = 96; // espessura das montanhas nas bordas

// chao de neve (depth 90: na frente do fundo preto, atras dos personagens)
var _chao = instance_create_depth(0, 0, 90, obj_neve_decor);
_chao.tipo = "chao";
_chao.w = _w;
_chao.h = _h;

// montanhas nas 4 bordas: [x, y, largura, altura]
var _paredes = [
    [0, 0, _w, _b],
    [0, _h - _b, _w, _b],
    [0, _b, _b, _h - _b * 2],
    [_w - _b, _b, _b, _h - _b * 2]
];

for (var i = 0; i < array_length(_paredes); i++)
{
    var _p = _paredes[i];
    var _m = instance_create_depth(_p[0], _p[1], 80, obj_neve_decor);
    _m.tipo = "rocha";
    _m.w = _p[2];
    _m.h = _p[3];
    neve_colisor(_p[0], _p[1], _p[2], _p[3]);
}

// pinheiros nas laterais, deixando o centro livre para a luta
var _arvores = [
    [180, 220], [300, 160], [1300, 170], [1420, 240],
    [170, 520], [1430, 560], [200, 860], [1400, 880],
    [320, 1040], [1280, 1030]
];

for (var i = 0; i < array_length(_arvores); i++)
{
    var _ax = _arvores[i][0];
    var _ay = _arvores[i][1];
    var _a = instance_create_depth(_ax, _ay, -_ay, obj_neve_decor);
    _a.tipo = "pinheiro";
    _a.w = 40;
    _a.h = 64;
    neve_colisor(_ax - 8, _ay - 10, 16, 10);
}

// jogador comeca na parte sul da arena
instance_create_depth(_w / 2, _h - _b - 100, 0, obj_player);
