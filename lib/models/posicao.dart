import 'package:meta/meta.dart';

/// Uma casa do tabuleiro.
///
/// A linha 0 e a do topo e a linha 5 e a do fundo, onde as fichas se apoiam.
@immutable
class Posicao {
  const Posicao(this.linha, this.coluna);

  final int linha;
  final int coluna;

  @override
  bool operator ==(Object other) =>
      other is Posicao && other.linha == linha && other.coluna == coluna;

  @override
  int get hashCode => Object.hash(linha, coluna);

  @override
  String toString() => 'Posicao($linha, $coluna)';
}
