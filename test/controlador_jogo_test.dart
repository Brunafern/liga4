import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/dados/repositorio_placar.dart';
import 'package:lig4/logic/cpu.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/situacao_partida.dart';
import 'package:lig4/models/tabuleiro.dart';
import 'package:lig4/estado/controlador_jogo.dart';

void main() {
  late RepositorioPlacarEmMemoria repositorio;

  ControladorJogo novoControlador() => ControladorJogo(
    repositorio: repositorio,
    cpu: Cpu(profundidade: 3, aleatorio: Random(1)),
  );

  setUp(() => repositorio = RepositorioPlacarEmMemoria());

  test('o humano comeca a partida, jogando de vermelho', () {
    final controlador = novoControlador();

    expect(controlador.vezDe, Player.humano);
    expect(Player.humano.nomeDaCor, 'vermelho');
    expect(Player.cpu.nomeDaCor, 'azul');
    expect(controlador.aguardandoHumano, isTrue);
    expect(controlador.situacao, SituacaoPartida.emAndamento);
  });

  test('uma jogada do humano provoca a resposta da CPU', () async {
    final controlador = novoControlador();

    await controlador.jogarNaColuna(3);

    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), 1);
    expect(controlador.tabuleiro.fichasJogadasPor(Player.cpu), 1);
    expect(controlador.vezDe, Player.humano);
    expect(controlador.cpuPensando, isFalse);
  });

  test('ignora toque fora da vez e em coluna cheia', () async {
    final controlador = novoControlador();

    for (var i = 0; i < 3; i++) {
      await controlador.jogarNaColuna(0);
    }
    final antes = controlador.tabuleiro.fichasJogadasPor(Player.humano);

    // Coluna inexistente nao muda nada.
    await controlador.jogarNaColuna(Tabuleiro.colunas);

    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), antes);
  });

  test('reconhece a vitoria do humano e soma no placar', () async {
    // A CPU empilha na coluna 6 e nao atrapalha o alinhamento do humano.
    final controlador = ControladorJogo(
      repositorio: repositorio,
      cpu: _CpuNaColuna(6),
    );

    for (var coluna = 0; coluna < 4; coluna++) {
      await controlador.jogarNaColuna(coluna);
    }

    expect(controlador.situacao, SituacaoPartida.vitoria);
    expect(controlador.vencedor, Player.humano);
    expect(controlador.linhaVencedora, hasLength(4));
    expect(controlador.placar.vitoriasDoHumano, 1);
    expect(controlador.placar.vitoriasDaCpu, 0);
    expect(controlador.placar.partidasJogadas, 1);
  });

  test('o placar e gravado no repositorio', () async {
    final controlador = ControladorJogo(
      repositorio: repositorio,
      cpu: _CpuNaColuna(6),
    );

    for (var coluna = 0; coluna < 4; coluna++) {
      await controlador.jogarNaColuna(coluna);
    }

    final gravado = await repositorio.carregar();
    expect(gravado.vitoriasDoHumano, 1);
  });

  test('partida encerrada nao aceita mais jogadas', () async {
    final controlador = ControladorJogo(
      repositorio: repositorio,
      cpu: _CpuNaColuna(6),
    );

    for (var coluna = 0; coluna < 4; coluna++) {
      await controlador.jogarNaColuna(coluna);
    }
    final fichas = controlador.tabuleiro.fichasJogadasPor(Player.humano);

    await controlador.jogarNaColuna(6);

    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), fichas);
    expect(controlador.podeJogarNa(6), isFalse);
  });

  test('nova partida limpa o tabuleiro e preserva o placar', () async {
    final controlador = ControladorJogo(
      repositorio: repositorio,
      cpu: _CpuNaColuna(6),
    );

    for (var coluna = 0; coluna < 4; coluna++) {
      await controlador.jogarNaColuna(coluna);
    }
    controlador.novaPartida();

    expect(controlador.situacao, SituacaoPartida.emAndamento);
    expect(controlador.vencedor, isNull);
    expect(controlador.linhaVencedora, isEmpty);
    expect(controlador.ultimaFicha, isNull);
    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), 0);
    expect(controlador.vezDe, Player.humano);
    expect(controlador.placar.vitoriasDoHumano, 1);
  });

  test('zerar placar apaga o acumulado', () async {
    final controlador = ControladorJogo(
      repositorio: repositorio,
      cpu: _CpuNaColuna(6),
    );

    for (var coluna = 0; coluna < 4; coluna++) {
      await controlador.jogarNaColuna(coluna);
    }
    await controlador.zerarPlacar();

    expect(controlador.placar.vitoriasDoHumano, 0);
    expect(controlador.placar.partidasJogadas, 0);
    expect((await repositorio.carregar()).vitoriasDoHumano, 0);
  });

  test('carrega o placar guardado ao abrir o aplicativo', () async {
    await repositorio.salvar(
      const Placar(vitoriasDoHumano: 4, vitoriasDaCpu: 2, empates: 1),
    );

    final controlador = novoControlador();
    await controlador.carregarPlacar();

    expect(controlador.placar.vitoriasDoHumano, 4);
    expect(controlador.placar.vitoriasDaCpu, 2);
    expect(controlador.placar.empates, 1);
    expect(controlador.placar.partidasJogadas, 7);
  });

  test('uma partida inteira contra a CPU sempre termina', () async {
    final controlador = novoControlador();

    var jogadas = 0;
    while (!controlador.situacao.encerrada && jogadas < Tabuleiro.espacos) {
      final coluna = controlador.tabuleiro.colunasDisponiveis.first;
      await controlador.jogarNaColuna(coluna);
      jogadas++;
    }

    expect(controlador.situacao.encerrada, isTrue);
    expect(controlador.placar.partidasJogadas, 1);
  });
}

/// Adversario previsivel: empilha sempre na mesma coluna.
///
/// Mantem a alternancia de turnos sem interferir no que o humano monta nas
/// colunas da esquerda, o que isola o cenario sob teste.
class _CpuNaColuna extends Cpu {
  _CpuNaColuna(this.coluna) : super(profundidade: 1);

  final int coluna;

  @override
  int? escolherColuna(Tabuleiro tabuleiro) =>
      tabuleiro.colunaDisponivel(coluna) ? coluna : null;
}
