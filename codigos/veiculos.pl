

:- encoding(utf8).

/*BASE DE CONHECIMENTO (FATOS)*/

% carro(Modelo, Marca, Categoria, Combustivel).
%   Categoria:   hatch | sedan | suv | minivan | picape | utilitario | esportivo
%   Combustivel: flex | gasolina | diesel | hibrido | eletrico
carro(mobi,            fiat,      hatch,      flex).
carro(onix,            chevrolet, hatch,      flex).
carro(dolphin,         byd,       hatch,      eletrico).
carro(corolla,         toyota,    sedan,      flex).
carro(corollahibrido, toyota,    sedan,      hibrido).
carro(seal,            byd,       sedan,      eletrico).
carro(havalh6,        gwm,       suv,        hibrido).
carro(spin,            chevrolet, minivan,    flex).
carro(strada,          fiat,      picape,     flex).
carro(hilux,           toyota,    picape,     diesel).
carro(sprinter,        mercedes,  utilitario, diesel).
carro(mustang,         ford,      esportivo,  gasolina).

% qlugares(Modelo, QuantidadeDePassageiros).
qlugares(mobi, 5).            qlugares(onix, 5).
qlugares(dolphin, 5).         qlugares(corolla, 5).
qlugares(corollahibrido, 5). qlugares(seal, 5).
qlugares(havalh6, 5).        qlugares(spin, 7).
qlugares(strada, 2).          qlugares(hilux, 5).
qlugares(sprinter, 3).        qlugares(mustang, 4).

% preco(Modelo, PrecoEmMilReais).
preco(mobi, 75).             preco(onix, 95).
preco(dolphin, 150).         preco(corolla, 160).
preco(corollahibrido, 185). preco(seal, 300).
preco(havalh6, 270).        preco(spin, 120).
preco(strada, 105).          preco(hilux, 300).
preco(sprinter, 330).        preco(mustang, 530).

% potencia(Modelo, PotenciaEmCV).
potencia(mobi, 75).          potencia(onix, 116).
potencia(dolphin, 95).       potencia(corolla, 175).
potencia(corollahibrido, 122). potencia(seal, 531).
potencia(havalh6, 393).     potencia(spin, 111).
potencia(strada, 107).       potencia(hilux, 204).
potencia(sprinter, 163).     potencia(mustang, 488).

% consumo(Modelo, KmPorLitroNaCidade).
% Veiculos eletricos NAO tem este fato (nao usam combustivel liquido).
consumo(mobi, 13.5).         consumo(onix, 13.3).
consumo(corolla, 11.5).      consumo(corollahibrido, 17.5).
consumo(havalh6, 15.0).     consumo(spin, 10.5).
consumo(strada, 12.0).       consumo(hilux, 9.5).
consumo(sprinter, 9.0).      consumo(mustang, 7.5).

% portamalas(Modelo, Litros).
% Picapes e utilitarios usam o fato carga/2 no lugar deste.
portamalas(mobi, 215).      portamalas(onix, 275).
portamalas(dolphin, 345).   portamalas(corolla, 470).
portamalas(corollahibrido, 470). portamalas(seal, 400).
portamalas(havalh6, 560).  portamalas(spin, 553).
portamalas(mustang, 382).

% carga(Modelo, CapacidadeDeCargaEmKg).
carga(strada, 650).
carga(hilux, 1000).
carga(sprinter, 1500).

% tracao(Modelo, Tipo).   Tipo: dianteira | traseira | integral (4x4)
tracao(mobi, dianteira).     tracao(onix, dianteira).
tracao(dolphin, dianteira).  tracao(corolla, dianteira).
tracao(corollahibrido, dianteira). tracao(seal, integral).
tracao(havalh6, integral).  tracao(spin, dianteira).
tracao(strada, dianteira).   tracao(hilux, integral).
tracao(sprinter, traseira).  tracao(mustang, traseira).

/*REGRAS LOGICAS*/
% REGRA 1 - economico(M)
% Um veiculo e economico se for eletrico OU se fizer 13 km/l ou mais.
% (Duas clausulas = "OU" logico em Prolog.)
economico(M) :-
    carro(M, _, _, eletrico).
economico(M) :-
    consumo(M, KmL),
    KmL >= 13.0.

% REGRA 2 - sustentavel(M)
% Sustentavel = movido a energia eletrica ou hibrido.
sustentavel(M) :-
    carro(M, _, _, Combustivel),
    member(Combustivel, [eletrico, hibrido]).
    
% REGRA 3 - esportivo(M)
% E esportivo se a categoria ja e "esportivo" OU se tem 400 cv ou mais.
% O "\+" (negacao) evita repetir o mesmo carro nas duas clausulas.
esportivo(M) :-
    carro(M, _, esportivo, _).
esportivo(M) :-
    potencia(M, CV),
    CV >= 400,
    \+ carro(M, _, esportivo, _).

% REGRA 4 - urbano(M)
% Bom para a cidade: todo hatch, ou um seda economico que nao seja esportivo.
urbano(M) :-
    carro(M, _, hatch, _).
urbano(M) :-
    carro(M, _, sedan, _),
    economico(M),
    \+ esportivo(M).
    
% REGRA 5 - familiar(M)
% Familiar: 7 lugares ou mais, OU 5-6 lugares com porta-malas >= 400 L.
familiar(M) :-
    qlugares(M, L),
    L >= 7.
familiar(M) :-
    qlugares(M, L),
    L >= 5, L < 7,
    portamalas(M, Litros),
    Litros >= 400.

% REGRA 6 - trabalho(M)
% Para trabalho: picape ou utilitario que carregue pelo menos 600 kg.
trabalho(M) :-
    carro(M, _, Categoria, _),
    member(Categoria, [picape, utilitario]),
    carga(M, Kg),
    Kg >= 600.

% REGRA 7 - fora_de_estrada(M)
% Off-road: SUV ou picape com tracao integral (4x4).
fora_de_estrada(M) :-
    tracao(M, integral),
    carro(M, _, Categoria, _),
    member(Categoria, [suv, picape]).
    
% REGRA 8 - faixa_preco(M, Faixa)
% Classifica o veiculo em uma faixa de preco (valores em mil reais).
faixa_preco(M, popular) :-
    preco(M, P), P =< 100.
faixa_preco(M, intermediario) :-
    preco(M, P), P > 100, P =< 200.
faixa_preco(M, premium) :-
    preco(M, P), P > 200, P =< 400.
faixa_preco(M, luxo) :-
    preco(M, P), P > 400.

% REGRA 9 - primeiro_carro(M)
% Indicado para quem vai comprar o primeiro carro:
% preco popular, economico e NAO esportivo.
primeiro_carro(M) :-
    faixa_preco(M, popular),
    economico(M),
    \+ esportivo(M).
    
% REGRA 10 - finalidade(M, F)
% Junta as classificacoes acima em um unico predicado.
% Permite perguntar tanto "para que serve a hilux?" quanto
% "quais carros servem para trabalho?".
finalidade(M, urbano)          :- urbano(M).
finalidade(M, familiar)        :- familiar(M).
finalidade(M, trabalho)        :- trabalho(M).
finalidade(M, fora_de_estrada) :- fora_de_estrada(M).
finalidade(M, esportivo)       :- esportivo(M).

% REGRA 11 - recomendar(Finalidade, Orcamento, M)
% Recomenda veiculos que atendem a finalidade e cabem no orcamento.
recomendar(Finalidade, Orcamento, M) :-
    finalidade(M, Finalidade),
    preco(M, P),
    P =< Orcamento.

/*PREDICADOS DE CONSULTA*/

% veiculos_por_finalidade(F, Lista)
% Devolve, em uma lista ordenada, todos os veiculos de uma finalidade.
veiculos_por_finalidade(F, Lista) :-
    findall(M, finalidade(M, F), Todos),
    sort(Todos, Lista).

% mais_barato(F, M, Preco)
% Encontra o veiculo mais barato de uma finalidade.
% Monta pares Preco-Modelo, ordena pelo preco e pega o primeiro.
mais_barato(F, M, Preco) :-
    findall(P-Mod, (finalidade(Mod, F), preco(Mod, P)), Pares),
    keysort(Pares, [Preco-M | _]).
    
% ficha(M)
% Mostra todas as informacoes e classificacoes de um veiculo.
ficha(M) :-
    carro(M, Marca, Categoria, Combustivel),
    preco(M, Preco),
    potencia(M, CV),
    qlugares(M, Lugares),
    faixa_preco(M, Faixa),
    findall(F, finalidade(M, F), Finalidades),
    format("~n=== ~w (~w) ===~n", [M, Marca]),
    format("Categoria:    ~w~n", [Categoria]),
    format("Combustivel:  ~w~n", [Combustivel]),
    format("Preco:        R$ ~w mil (~w)~n", [Preco, Faixa]),
    format("Potencia:     ~w cv~n", [CV]),
    format("Lugares:      ~w~n", [Lugares]),
    format("Finalidades:  ~w~n", [Finalidades]),
    ( economico(M)   -> writeln("-> Veiculo economico")   ; true ),
    ( sustentavel(M) -> writeln("-> Veiculo sustentavel") ; true ).

% demo
% Executa os exemplos de consulta (util na apresentacao).
demo :-
    writeln("1) Quais veiculos sao economicos?"),
    findall(M, economico(M), L1), writeln(L1), nl,

    writeln("2) Para que serve a hilux?"),
    findall(F, finalidade(hilux, F), L2), writeln(L2), nl,

    writeln("3) Carros familiares ate R$ 200 mil:"),
    findall(M, recomendar(familiar, 200, M), L3), writeln(L3), nl,

    writeln("4) Bons para primeiro carro:"),
    findall(M, primeiro_carro(M), L4), writeln(L4), nl,

    writeln("5) Veiculo de trabalho mais barato:"),
    mais_barato(trabalho, M5, P5),
    format("~w por R$ ~w mil~n~n", [M5, P5]),

    writeln("6) Veiculos fora de estrada:"),
    veiculos_por_finalidade(fora_de_estrada, L6), writeln(L6), nl,

    writeln("7) Veiculos sustentaveis e em que faixa de preco estao:"),
    forall(sustentavel(M7),
           ( faixa_preco(M7, Fx), format("   ~w: ~w~n", [M7, Fx]) )),

    writeln("8) Ficha completa do corollahibrido:"),
    ficha(corollahibrido).

/*EXEMPLOS DE CONSULTAS E RESULTADOS (obtidos no SWI-Prolog 10)

   1) Quais veiculos sao economicos?
      ?- economico(M).
      M = dolphin ; M = seal ; M = mobi ; M = onix ;
      M = corollahibrido ; M = havalh6.

   2) Para que serve a hilux?
      ?- finalidade(hilux, F).
      F = trabalho ; F = fora_de_estrada.

   3) Quais carros familiares custam ate R$ 200 mil?
      ?- recomendar(familiar, 200, M).
      M = spin ; M = corolla ; M = corollahibrido.

   4) Quais sao bons para o primeiro carro?
      ?- primeiro_carro(M).
      M = mobi ; M = onix.
   
   5) Qual o veiculo de trabalho mais barato?
      ?- mais_barato(trabalho, M, P).
      M = strada, P = 105.

   6) Quais veiculos andam fora de estrada?
      ?- veiculos_por_finalidade(fora_de_estrada, L).
      L = [havalh6, hilux].

   7) Em que faixa de preco esta o mustang?
      ?- faixa_preco(mustang, F).
      F = luxo.

   8) O mobi e esportivo?
      ?- esportivo(mobi).
      false.
   9) Ficha completa de um veiculo:
      ?- ficha(seal).
      === seal (byd) ===
      Categoria:    sedan
      Combustivel:  eletrico
      Preco:        R$ 300 mil (premium)
      Potencia:     531 cv
      Lugares:      5
      Finalidades:  [familiar,esportivo]
      -> Veiculo economico
      -> Veiculo sustentavel
*/
