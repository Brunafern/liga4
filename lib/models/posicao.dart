import 'package:meta/meta.dart';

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
