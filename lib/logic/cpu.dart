import 'dart:math';

import 'package:lig4/models/player.dart';
import 'package:lig4/models/tabuleiro.dart';

/// Escolhe a jogada da CPU com busca minimax e poda alfa-beta.
///
/// A CPU olha [profundidade] jogadas a frente. Quando nenhuma jogada se
/// destaca, sorteia entre as empatadas, para as partidas nao ficarem todas
/// iguais.
class Cpu {
  Cpu({this.profundidade = 5, Random? aleatorio})
    : _aleatorio = aleatorio ?? Random();

  final int profundidade;
  final Random _aleatorio;

  static const int _vitoria = 1000000;

  /// Pontuacao de uma janela de 4 casas conforme quantas fichas ja tem.
  static const Map<int, int> _pesoPorQuantidade = {2: 10, 3: 100};

  /// A coluna onde a CPU vai jogar, ou `null` se o tabuleiro estiver cheio.
  int? escolherColuna(Tabuleiro tabuleiro) {
    final disponiveis = tabuleiro.colunasDisponiveis;
    if (disponiveis.isEmpty) return null;

    final simulacao = tabuleiro.copiar();
    var melhorNota = -_vitoria * 2;
    var melhores = <int>[];

    for (final coluna in _ordenarPeloCentro(disponiveis)) {
      simulacao.soltarFicha(coluna, Player.cpu);
      final nota = _minimax(
        simulacao,
        profundidade - 1,
        -_vitoria * 2,
        _vitoria * 2,
        maximizando: false,
      );
      simulacao.desfazer(coluna);

      if (nota > melhorNota) {
        melhorNota = nota;
        melhores = [coluna];
      } else if (nota == melhorNota) {
        melhores.add(coluna);
      }
    }

    return melhores[_aleatorio.nextInt(melhores.length)];
  }

  /// Colunas centrais primeiro: a poda alfa-beta corta mais ramos assim.
  List<int> _ordenarPeloCentro(List<int> colunas) {
    const centro = Tabuleiro.colunas ~/ 2;
    return [...colunas]
      ..sort((a, b) => (a - centro).abs().compareTo((b - centro).abs()));
  }

  int _minimax(
    Tabuleiro tabuleiro,
    int profundidadeRestante,
    int alfa,
    int beta, {
    required bool maximizando,
  }) {
    if (tabuleiro.linhaVencedoraDe(Player.cpu) != null) {
      return _vitoria + profundidadeRestante;
    }
    if (tabuleiro.linhaVencedoraDe(Player.humano) != null) {
      return -_vitoria - profundidadeRestante;
    }

    final disponiveis = tabuleiro.colunasDisponiveis;
    if (disponiveis.isEmpty) return 0;
    if (profundidadeRestante == 0) return _avaliar(tabuleiro);

    var limiteInferior = alfa;
    var limiteSuperior = beta;
    var melhor = maximizando ? -_vitoria * 2 : _vitoria * 2;

    for (final coluna in _ordenarPeloCentro(disponiveis)) {
      tabuleiro.soltarFicha(coluna, maximizando ? Player.cpu : Player.humano);
      final nota = _minimax(
        tabuleiro,
        profundidadeRestante - 1,
        limiteInferior,
        limiteSuperior,
        maximizando: !maximizando,
      );
      tabuleiro.desfazer(coluna);

      if (maximizando) {
        melhor = max(melhor, nota);
        limiteInferior = max(limiteInferior, melhor);
      } else {
        melhor = min(melhor, nota);
        limiteSuperior = min(limiteSuperior, melhor);
      }

      if (limiteSuperior <= limiteInferior) break;
    }

    return melhor;
  }

  /// Heuristica: soma o valor de todas as janelas de 4 casas do tabuleiro.
  ///
  /// Janelas da CPU contam positivo, as do humano negativo. A coluna central
  /// recebe um bonus porque participa de mais alinhamentos.
  int _avaliar(Tabuleiro tabuleiro) {
    var nota = 0;

    const centro = Tabuleiro.colunas ~/ 2;
    for (var linha = 0; linha < Tabuleiro.linhas; linha++) {
      if (tabuleiro.em(linha, centro) == Player.cpu) nota += 6;
      if (tabuleiro.em(linha, centro) == Player.humano) nota -= 6;
    }

    for (final [deltaLinha, deltaColuna] in const [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ]) {
      for (var linha = 0; linha < Tabuleiro.linhas; linha++) {
        for (var coluna = 0; coluna < Tabuleiro.colunas; coluna++) {
          final fimLinha = linha + deltaLinha * (Tabuleiro.alinhamentoVencedor - 1);
          final fimColuna =
              coluna + deltaColuna * (Tabuleiro.alinhamentoVencedor - 1);
          if (fimLinha < 0 ||
              fimLinha >= Tabuleiro.linhas ||
              fimColuna < 0 ||
              fimColuna >= Tabuleiro.colunas) {
            continue;
          }

          nota += _avaliarJanela(
            tabuleiro,
            linha,
            coluna,
            deltaLinha,
            deltaColuna,
          );
        }
      }
    }

    return nota;
  }

  int _avaliarJanela(
    Tabuleiro tabuleiro,
    int linha,
    int coluna,
    int deltaLinha,
    int deltaColuna,
  ) {
    var daCpu = 0;
    var doHumano = 0;

    for (var passo = 0; passo < Tabuleiro.alinhamentoVencedor; passo++) {
      final casa = tabuleiro.em(
        linha + deltaLinha * passo,
        coluna + deltaColuna * passo,
      );
      if (casa == Player.cpu) daCpu++;
      if (casa == Player.humano) doHumano++;
    }

    // Janela disputada nao vale nada para nenhum lado.
    if (daCpu > 0 && doHumano > 0) return 0;
    if (daCpu > 0) return _pesoPorQuantidade[daCpu] ?? 0;
    if (doHumano > 0) return -(_pesoPorQuantidade[doHumano] ?? 0);
    return 0;
  }
}
