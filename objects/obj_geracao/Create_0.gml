/// @description Inserir descrição aqui
// Você pode escrever seu código neste editor
var _dados       = cria_grid();
grid        = _dados.grid;
lista_salas = _dados.lista;
grid_ids    = _dados.ids;


_dados = calcula_dist(grid);

dist = _dados.dist;
fila = _dados.fila;


define_salas(grid, fila);

portas      = detecta_portas(grid, lista_salas, grid_ids);

