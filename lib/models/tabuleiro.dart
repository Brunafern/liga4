import 'package:lig4/models/player.dart';
import 'package:lig4/models/posicao.dart';

class Tabuleiro {
  Tabuleiro()
    : _casas = List.generate(
        linhas,
        (_) => List<Player?>.filled(colunas, null),
        growable: false,
      );

  Tabuleiro._(this._casas);

  static const int linhas = 6;
  static const int colunas = 7;
  static const int espacos = linhas * colunas;
  static const int fichasPorJogador = espacos ~/ 2;

  static const int alinhamentoVencedor = 4;

  final List<List<Player?>> _casas;

  Player? em(int linha, int coluna) => _casas[linha][coluna];

  int fichasJogadasPor(Player jogador) {
    var total = 0;
    for (final linha in _casas) {
      for (final casa in linha) {
        if (casa == jogador) total++;
      }
    }
    return total;
  }

  int fichasRestantesDe(Player jogador) =>
      fichasPorJogador - fichasJogadasPor(jogador);

  bool colunaDisponivel(int coluna) =>
      coluna >= 0 && coluna < colunas && _casas[0][coluna] == null;

  List<int> get colunasDisponiveis => [
    for (var coluna = 0; coluna < colunas; coluna++)
      if (colunaDisponivel(coluna)) coluna,
  ];

  bool get estaCheio => colunasDisponiveis.isEmpty;

  Posicao? soltarFicha(int coluna, Player jogador) {
    if (coluna < 0 || coluna >= colunas || !colunaDisponivel(coluna)) {
      return null;
    }

    for (var linha = linhas - 1; linha >= 0; linha--) {
      if (_casas[linha][coluna] == null) {
        _casas[linha][coluna] = jogador;
        return Posicao(linha, coluna);
      }
    }
    return null;
  }

  void desfazer(int coluna) {
    for (var linha = 0; linha < linhas; linha++) {
      if (_casas[linha][coluna] != null) {
        _casas[linha][coluna] = null;
        return;
      }
    }
  }

  static const List<List<int>> _direcoes = [
    [0, 1],
    [1, 0],
    [1, 1],
    [1, -1],
  ];

  List<Posicao>? linhaVencedoraEm(Posicao posicao) {
    final jogador = _casas[posicao.linha][posicao.coluna];
    if (jogador == null) return null;

    for (final [deltaLinha, deltaColuna] in _direcoes) {
      final sequencia = <Posicao>[posicao];

      for (final sentido in [1, -1]) {
        var linha = posicao.linha + deltaLinha * sentido;
        var coluna = posicao.coluna + deltaColuna * sentido;

        while (_dentro(linha, coluna) && _casas[linha][coluna] == jogador) {
          sequencia.add(Posicao(linha, coluna));
          linha += deltaLinha * sentido;
          coluna += deltaColuna * sentido;
        }
      }

      if (sequencia.length >= alinhamentoVencedor) {
        sequencia.sort((a, b) {
          final porLinha = a.linha.compareTo(b.linha);
          return porLinha != 0 ? porLinha : a.coluna.compareTo(b.coluna);
        });
        return sequencia;
      }
    }
    return null;
  }

  List<Posicao>? linhaVencedoraDe(Player jogador) {
    for (var linha = 0; linha < linhas; linha++) {
      for (var coluna = 0; coluna < colunas; coluna++) {
        if (_casas[linha][coluna] != jogador) continue;
        final vencedora = linhaVencedoraEm(Posicao(linha, coluna));
        if (vencedora != null) return vencedora;
      }
    }
    return null;
  }

  bool _dentro(int linha, int coluna) =>
      linha >= 0 && linha < linhas && coluna >= 0 && coluna < colunas;

  Tabuleiro copiar() => Tabuleiro._([
    for (final linha in _casas) List<Player?>.of(linha),
  ]);

  void limpar() {
    for (var linha = 0; linha < linhas; linha++) {
      for (var coluna = 0; coluna < colunas; coluna++) {
        _casas[linha][coluna] = null;
      }
    }
  }
}
