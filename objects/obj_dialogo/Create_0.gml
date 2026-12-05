if (!variable_instance_exists(id, "linhas")) linhas = ["..."];
if (!variable_instance_exists(id, "nome"))   nome   = "";

indice           = 0;
texto_visivel    = 0;     // quantos caracteres já apareceram
velocidade_texto = 0.6;   // maior = digita mais rápido
espera           = 2;     // ignora o 1º frame (evita pular a 1ª fala)
depth            = -10000;