depth = -y;

if (!checado)
{
    checado = true;
    aberto  = usado_existe(chave);
}

var _era = (variable_global_exists("no_passado") && global.no_passado) ? "passado" : "presente";
na_epoca = (meu_tempo == "ambos" || meu_tempo == _era);

if (!na_epoca || aberto || menu_aberto()) exit;

if (jogador_perto(x, y) && keyboard_check_pressed(ord("F")))
{
    aberto = true;
    usado_marca(chave);

    var _itens;
    if (loot == "sorte")
        _itens = sorteia_bau(2);
    else if (loot == "suprimento")
        _itens = [choose(["pocao", irandom_range(1, 3)], ["flecha", irandom_range(8, 15)])];
    else
        _itens = [[loot, 1]];   // item garantido (grimorios)

    var _txt = "";

    for (var i = 0; i < array_length(_itens); i++)
    {
        var _id  = _itens[i][0];
        var _q   = _itens[i][1];
        var _add = inv_add(_id, _q);

        if (_add < _q)   // nao coube: o resto cai no chao
        {
            var _d = instance_create_depth(x + 22 + i * 16, y + 6, depth, obj_item_mundo);
            _d.item_id = _id;
            _d.qtd     = _q - _add;
        }

        _txt += item_info(_id).nome + ((_q > 1) ? " x" + string(_q) : "");
        if (i < array_length(_itens) - 1) _txt += ", ";
    }

    mostra_msg("Bau: " + _txt);
}
