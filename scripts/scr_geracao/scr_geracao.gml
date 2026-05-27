// Os recursos de script mudaram para a v2.3.0; veja
// https://help.yoyogames.com/hc/en-us/articles/360005277377 para obter mais informações


//Informações base do mapa
//Tamanho da grid
#macro SIZE 64
//Quantidade de colunas e linhas
#macro GRID_W 20
#macro GRID_H 16

//Definindo a quantidade de salas
#macro MAX_SALAS 20
#macro MIN_SALAS 10


//Posição inicial na grid
#macro GRID_X 10
#macro GRID_Y 8


//Macro para definir as portas
#macro PORTA_C 1
#macro PORTA_D 2
#macro PORTA_B 4
#macro PORTA_E 8    


//Criando uma lista de tipos de salas
enum TIPO_SALA
{
    vazio,
    normal,
    inicio,
    boss,
    tesouro
}

enum NOME_DIR
{
    direita,
    cima,
    esquerda,
    baixo
}


enum EIXO
{
    x,
    y
}


//Construtor da estrutura de uma sala
function cria_sala(_x, _y, _id = -1) constructor 
{
    x = _x;
    y = _y;
    
    //Contador de id da sala para não repetir
    static _contador = 0;
    
    //Se a pessoa não passou o id
    if (_id == -1)
    {
        id = _contador;
        
        //Aumento o numero do contador
        _contador++;
    }
    else //Eu passei um id para essa sala
    {
        id = _id;
    }
    
}

//Função para criar a minha grid
function cria_grid()
{
    var _grid = [0, 0];
    
    //Preenchendo a grid
    for (var i = 0; i < GRID_W; i++)
    {
        for (var j = 0; j < GRID_H; j++)
        {
            //Dando o valor de -1 para cada item na grid?
            _grid[i, j] = TIPO_SALA.vazio;
        }
    }
    
    //TODO chamar o cria salas
    var _grid_com_salas = cria_salas(_grid);
    
    return _grid_com_salas;
}    

//Função para criar as salas do meu mapa
function cria_salas(_grid)
{
    
    //Criando uma grid para salvar o id da sala
    var _grid_ids = [0, 0];
    
    //Iterado pela grid ids para limpar o array 2d
    for (var i = 0; i < GRID_W; i++)
    {
        for (var j = 0; j < GRID_H; j++)
        {
            //O valor padrão será -1
            _grid_ids[i, j] = -1;
        }
    }
    
    //Definindo a sala inicial
    var _x = GRID_X;
    var _y = GRID_Y;
    
    var _sala = new cria_sala(_x, _y);
    
    var _lista_salas = [_sala];
    
    
    //Avisando que essa posição tem a sala inicial
    _grid[_x, _y] = TIPO_SALA.inicio;
    
    //Defini um tipo de sala, eu vou passar o id dessa fala para a minha grid de ids
    _grid_ids[_x, _y] = _sala.id;
    
    //Preciso saber para qual direção eu vou andar
    var _direcoes = [
                    [1, 0],     //Direita   - 0
                    [0, -1],    //Cima      - 1
                    [-1, 0],    //Esquerda  - 2
                    [0, 1],     //Baixo     - 3
    ]
    
    //Eu preciso escolher de forma aleatória uma direção
    var _dir = irandom(3);
    
    //Definindo a quantidade de salas criadas
    var _qtd_salas = irandom_range(MIN_SALAS, MAX_SALAS);
    
    
    //Condição de encerramento do while se der ruim
    var _tentativas = 1000;
    
    
    //Fazendo ele criar as demais salas enquanto tiver sala para criar
    while(_qtd_salas > 0)
    {
        //Diminuindo as tentativas e saindo do loop se elas acabarem
        _tentativas--;
        if (_tentativas <= 0) break;
            
        
        //Mudando de direção com base em uma chance
        var _chance = random(100);
        if (_chance > 50)
        {
            _dir = irandom(3);
        }
        
        
        
        //Decidindo para onde eu estou indo
        var _dir_x = _x + _direcoes[_dir, EIXO.x];
        var _dir_y = _y + _direcoes[_dir, EIXO.y];
        
        
        //Garantindo que eu não estou indo para fora da minha grid
        //Se eu saí da grid por algum lugar, eu volto
        if (_dir_x < 0 or _dir_y < 0 or _dir_x > GRID_W-1 or _dir_y > GRID_H-1) continue;
            
        //Só chego aqui se eu estou dentro da grid
        //Checando se a próxima sala esta livre
        var _prox_sala = _grid[_dir_x, _dir_y];
        if (_prox_sala != TIPO_SALA.vazio) continue;
            
        
        //Antes de criar a sala eu vou ver quantos vizinhos ele tem
        var _qtd_vizinhos = conta_vizinhos(_grid, _dir_x, _dir_y);
        //show_message(_qtd_vizinhos);
        
        //SE ele possui muitos vizinhos, eu vou mandar ele voltar para o começo
        if (_qtd_vizinhos > 1)
        {
            //Tem chance dele voltar para o começo
            _chance = random(100);
            if (_chance > 70)
            {
                _x = GRID_X;
                _y = GRID_Y;
                continue;
            }
            else if (_chance > 40)
            {
                //Eu volto para o meio da minha lista SE a lista de salas for grande o suf
                var _tam_lista = array_length(_lista_salas);
                if (_tam_lista > 8)
                {
                    var _indice = _tam_lista div 2;
                    //Voltando para o meio da lista
                    var _pos = _lista_salas[_indice];
                    
                    
                    //Atualizando a posição x e y
                    _x = _pos.x;
                    _y = _pos.y;
                    continue;
                }
            }
        }
        
        
        //Só chego aqui se estou dentro da grid e a sala esta livre
        //Vou avisar que a sala atual é normal
        _grid[_dir_x, _dir_y] = TIPO_SALA.normal;
        
        
        //Criei a sala, eu diminuo a quantidade de salas que devem ser criadas
        _qtd_salas--;
        
        //Criei a sala normal, eu vou para a posição dela
        _x = _dir_x;
        _y = _dir_y;
        
        //Criei a sala, eu vou colocar ela na lista de salas
        var _sala_nova = new cria_sala(_x, _y);
        
        
        //Salvando o id da sala nova na array de ids
        _grid_ids[_x, _y] = _sala_nova.id;
        
        array_push(_lista_salas, _sala_nova);
        
        //Dando uma chance dele tentar expandir a sala que eu acabei de criar
        var _expande = random(1);
        if (_expande > 0.7)
        {
            //Definindo uma chance de poder expandir a sala mais de uma vez
            var _valor = 0;
            repeat(3)
            {
                
                var _sala_extra = expande_sala(_grid, _x, _y, _sala_nova.id);
                
                //Se a sala extra for false, é que deu ruim
                if (_sala_extra != false)
                {
                    //Criei a sala, preciso adicionar ela na minha lista de salas
                    array_push(_lista_salas, _sala_extra);
                    
                    //Atualizando a minha posição x e y para a da  sala que foi expandida
                    _x = _sala_extra.x;
                    _y = _sala_extra.y;
                    
                    //Preciso salvar o id dela na minha grid de ids
                    _grid_ids[_x, _y] = _sala_extra.id;
                }
                
                
                //Aumento o tamanho do valor
                _valor++;
                
                //Vou dar uma chance dele vazar daqui
                var _finaliza = random(_valor);
                
                if (_finaliza > 1)
                {
                    break;
                }
                
            }
        }

    }
    
    
    var _dados = 
    {
        grid    : _grid,
        lista   : _lista_salas,
        ids     : _grid_ids
    };
    
    
    
    //Devolvendo a grid modificada com as salas
    return _dados;
    
}



//Função para contar quantos vizinhos a celula possui
function conta_vizinhos(_grid, _x, _y)
{
    //Variável com a quantidade de vizinhos
    var _qtd_vizinhos = 0;
    
    //Variável com as direções
    var _direcoes = [[1, 0], [0, -1], [-1, 0], [0, 1]];
    
    
    //Checando os vizinhos
    for (var i = 0; i < 4; i++)
    {
        //Olhando para o primeiro vizinho
        var _vx = _x + _direcoes[i, EIXO.x];
        var _vy = _y + _direcoes[i, EIXO.y];
        
        //Garantindo que eu só vou olhar dentro da grid
        if (_vx < 0 or _vy < 0 or _vx > GRID_W-1 or _vy > GRID_H-1) continue;
            
        //Só chego aqui se ele esta dentro da grid
        var _vizinho = _grid[_vx, _vy];
        
        //Se o vizinho não esta vazio, eu tenho vizinho
        if (_vizinho != TIPO_SALA.vazio) _qtd_vizinhos++;
    }
    
    return _qtd_vizinhos;
    
    
}


//Calculando a distância de cada sala da sala inicial
function calcula_dist(_grid)
{
    //Criando um array igual a minha grid para ter o valor da distância
    var _dist = [0, 0];
    
    //Limpando o array dist
    for (var i = 0; i < GRID_W; i++)
    {
        for (var j = 0; j < GRID_H; j++)
        {
            //Limpando a dist
            _dist[i, j] = -1;
        }
    }
    
    //Definindo a posição inicial da minha grid
    var _sala = new cria_sala(GRID_X, GRID_Y);
    
    //Definindo a distânci da primeira sala criada
    var _x = _sala.x;
    var _y = _sala.y;
    _dist[_x, _y] = 0;
    
    //Criando uma fila para listar todas as salas que eu já dei uma distância
    var _fila = [_sala];
    
    
    //array com as direções
    var _direcoes = [[1, 0], [0, -1], [-1, 0], [0, 1]];
    
    //Definir onde eu estou dentro da fila
    var _pos = 0;
    
    //Iterando por toda a minha fila até acabarem os itens dela
    while (_pos < array_length(_fila))
    {
        //Código de rodar por todo array até cansar
        //Pegando a sala atual
        var _atual = _fila[_pos];
        
        //Aumentando o valor do pos para garantir que eventualmente eu saio desse loop
        _pos++;
        
        _x = _atual.x;
        _y = _atual.y;
        
        //Verificando os meus vizinhos
        for (var i = 0; i < 4; i++)
        {
            //Pegando a direção de cada vizinha
            var _vx = _x + _direcoes[i, 0];
            var _vy = _y + _direcoes[i, 1];
            
            //garantindo que eu estou dentro da grid
            if (_vx < 0 or _vy < 0 or _vx > GRID_W-1 or _vy > GRID_H-1) continue;
                
            //Só chego aqui se eu estou dentro da grid
            var _vizinho = _grid[_vx, _vy];
            
            //Se o vizinho for vazio, eu não faço nada
            if (_vizinho == TIPO_SALA.vazio) continue;
                
            //Só chego aqui se o vizinho é válido
            //Verificando se eu ainda não chequei a distância desse vizinho
            if (_dist[_vx, _vy] != -1) continue;
                
            //Só chego aqui se o vizinho não e vazio e eu ainda não dei uma distância para ele
            
            //Definindo a distância do vizinho
            //É a minha distância mais 1
            _dist[_vx, _vy] = _dist[_x, _y] + 1;
            
            //Colocando esse vizinho na minha fila de coisas que eu fiz
            var _sala_vizinha = new cria_sala(_vx, _vy);
            
            array_push(_fila, _sala_vizinha);
        }
        
    }
    
    //Mostrando o que eu fiz
    
    var _dados =
    {
        dist: _dist,
        fila: _fila
    }
    
    //Retornando a minha distância
    return _dados;
    
}


function define_salas(_grid, _fila)
{
    //Definindo o que cada sala vai ser
    
    //Ultimo item da fila é o boss
    var _tam = array_length(_fila) - 1;
    var _sala_boss = _fila[_tam];
    
    //Definindo o X e o Y da sala do boss
    var _bx = _sala_boss.x;
    var _by = _sala_boss.y;
    
    _grid[_bx, _by] = TIPO_SALA.boss;
    
    
    //Defindo a posição do tesouro
    
    var _metade = _tam div 2;
    
    var _sala_tesouro = fila[_metade];
    
    var _tx = _sala_tesouro.x;
    var _ty = _sala_tesouro.y;
    
    _grid[_tx, _ty] = TIPO_SALA.tesouro;
    
}

//Função para tentar expandir a sala
function expande_sala(_grid, _x, _y, _id)
{
    //Definindo a direção
    var _dir = irandom(3);
    
    //Array com direções
    var _direcoes = [[1, 0], [0, -1], [-1, 0], [0, 1]];
    
    
    //Definindo meu x e y
    var _dx = _x + _direcoes[_dir, 0];
    var _dy = _y + _direcoes[_dir, 1];
    
    
    //Garantindo que eu estou dentro do meu array
    if (_dx < 0 or _dy < 0 or _dx > GRID_W-1 or _dy > GRID_H-1) return false;
        
    //Só chego aqui se eu estou dentro da grid
    //Checando se a próxima celula esta livre
    var _prox = _grid[_dx, _dy];
    
    if (_prox == TIPO_SALA.vazio)
    {
        //Agora eu vou falar que essa sala aqui é uma sala normal
        _grid[_dx, _dy] = TIPO_SALA.normal;
        
        //Criando essa sala com o ID que me foi passado
        var _sala = new cria_sala(_dx, _dy, _id);
        
        //Devolvendo a sala que eu acabei de criar
        return _sala;
        
    }
    
    
    //Se eu cheguei até aqui é porque eu falhei feio
    return false;
}


//Função para detectar as portas de cada sala
function detecta_portas(_grid, _salas_criadas, _grid_ids)
{
    //Eu vou criar um array que vai salvar as portas
    var _portas = [0, 0];
    var _qtd_salas = array_length(_salas_criadas);
    
    
    //Preenchendo o array das portas
    for (var i = 0; i < GRID_W; i++)
    {
        for (var j = 0; j < GRID_H; j++)
        {
            _portas[i, j] = 0;
        }
    }
    
    //Olhando pela minha lista de salas
    for (var i = 0; i < _qtd_salas; i++)
    {
        //pegando a sala atual
        var _atual = _salas_criadas[i];
        var _id    = _atual.id;
        
        
        
        
        //Pegando a posição da sala atual
        var _x = _atual.x;
        var _y = _atual.y;
        
        //Definindo portas na posição do array de portas
        _portas[_x, _y] = 0;
        
        //A sala esta vazia E o id do vizinho é diferente do meu id
        //Checando a porta de cima
        if (_y > 0 && _grid[_x, _y - 1] != TIPO_SALA.vazio && _id != _grid_ids[_x, _y - 1])         _portas[_x, _y] += PORTA_C; 
            
        //Porta da direita
        if (_x < GRID_W-1 && _grid[_x + 1, _y] != TIPO_SALA.vazio && _id != _grid_ids[_x + 1, _y])  _portas[_x, _y] += PORTA_D;
            
        //Porta baixo
        if (_y < GRID_H-1 && _grid[_x, _y + 1] != TIPO_SALA.vazio && _id != _grid_ids[_x, _y + 1])  _portas[_x, _y] += PORTA_B;
            
        //Porta Esquerda
        if (_x > 0 && _grid[_x - 1, _y] != TIPO_SALA.vazio && _id != _grid_ids[_x - 1, _y])         _portas[_x, _y] += PORTA_E;
    }
    
    return _portas;
}



//Função para desenhar o mapa
function desenha_mapa(_grid, _portas, _grid_ids)
{
    //Desenhando as colunas
    for (var i = 0; i < GRID_W; i++)
    {
        //draw_line(i * SIZE, 0, i * SIZE, GRID_H * SIZE);
    }
    //Desenhando as linhas
    for (var j = 0; j < GRID_H; j++)
    {
        //draw_line(0, j * SIZE, GRID_W * SIZE, j * SIZE);
    }
    
    
    //Desenhando as salas
    for (var i = 0; i < GRID_W; i++)
    {
        for (var j = 0; j < GRID_H; j++)
        {
            //Salvando a sala atual
            var _sala_atual = _grid[i, j];
            
            //Variáveis de posição
            var _x1     = i * SIZE;
            var _y1     = j * SIZE;
            var _x2     = _x1 + SIZE;
            var _y2     = _y1 + SIZE;
            var _cx     = i * SIZE + SIZE/2;
            var _cy     = j * SIZE + SIZE/2;
            var _txt    = "N";
            var _cor    = c_white;
            //Pegando o meu id
            var _id     = _grid_ids[i, j];
            
            
            
            //Se a sala atual não esta vazia, eu desenho ela
            if (_sala_atual != TIPO_SALA.vazio)
            {
                
                //Ajustando o texto
                switch(_sala_atual)
                {
                    case TIPO_SALA.boss     : _txt = "B"; _cor = c_red; break;
                    case TIPO_SALA.inicio   : _txt = "I"; _cor = c_aqua; break;
                    case TIPO_SALA.tesouro  : _txt = "T"; _cor = c_yellow; break;
                }
                
                //Cor de fundo
                draw_set_colour(_cor);
                draw_rectangle(_x1, _y1, _x2, _y2, false);
                //Bordas
                draw_set_colour(c_black);
                //draw_rectangle(_x1, _y1, _x2, _y2, true);
                
                //Desenhando uma borda por vez
                var _l = 2;
                
                //Pegando os meus vizinhos
                //Se eu posso olhar o vizinho eu pego o valor do grid id, caso contrário é -1 o valor dele
                var _vizinho_c = j > 0 ? _grid_ids[i, j - 1] : -1;
                
                //Vizinho debaixo
                var _vizinho_b = j < GRID_H - 1 ? _grid_ids[i, j + 1] : -1;
                
                //Vizinho da esquerda
                var _vizinho_e = i > 0 ? _grid_ids[i - 1, j] : -1;
                
                //Vizinho da direita
                var _vizinho_d = i < GRID_W - 1 ? _grid_ids[i + 1, j] : -1;
                
                
                //Só vou desenhar as linhas se o meu vizinho não sou eu mesmo
                //Ou seja, se o meu id for o mesmo do meu vizinho, não tem divisão entre a gente
                
                //Borda de cima
                //Só desenho a borda de cima se o meu ID não for o mesmo do vizinho de cima
                if (_id != _vizinho_c)
                    draw_line_width(_x1, _y1, _x2, _y1, _l);
                
                
                //Borda debaixo
                //Só desenho se o meu id e do meu vizinho forem diferentes
                if (_id != _vizinho_b)
                    draw_line_width(_x1, _y2,_x2, _y2, _l);
                
                //borda esquerda
                if (_id != _vizinho_e)
                    draw_line_width(_x1, _y1, _x1, _y2, _l)
                
                //Borda direita
                if (_id != _vizinho_d)
                    draw_line_width(_x2, _y1, _x2, _y2, _l);
                
                //Desenhando o texto do tipo de sala
                draw_set_halign(1);
                draw_set_valign(1);
                
                //Motrando o id de cada sala
                //_txt = _grid_ids[i, j];
                
                draw_text(_cx, _cy, _txt);
                
                
               
                
                
                
                //Desenhando as portas
                //Pegando a porta atual
                var _porta = _portas[i, j];
                
                //Variáveis para as portas
                var _tam = SIZE / 4;
                var _esp = SIZE/10;
                
                var _cor_porta = c_orange;
                draw_set_colour(_cor_porta);
                //Desenhando a porta de cima SE tiver porta em cima
                //Esta checando se o valor da minha porta tem algum bit referente à prota de cima 
                if (_porta & PORTA_C)
                {
                    //Tem porta de cima
                    //Vou desenhar o quadrado em cima
                    draw_rectangle(_cx - _tam, _y1, _cx + _tam, _y1 + _esp, false);
                }
                //Porta direita
                if (_porta & PORTA_D) draw_rectangle(_x2, _cy - _tam, _x2 - _esp, _cy + _tam, false);
                
                //Porta baixo
                if (_porta & PORTA_B) draw_rectangle(_cx - _tam, _y2, _cx + _tam, _y2 - _esp, false);
                    
                //Porta da esquerda
                if (_porta & PORTA_E) draw_rectangle(_x1, _cy - _tam, _x1 + _esp, _cy + _tam, false);
                
                
                
                //Desenhando a quantidade de portas
                draw_set_colour(c_black);
                //draw_text(_cx, _cy, _porta);
                
                draw_set_halign(-1);
                draw_set_valign(-1);
                draw_set_colour(-1);
                
            }
            
        }
    }
    
}


