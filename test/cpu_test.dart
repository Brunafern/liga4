import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/logic/cpu.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/tabuleiro.dart';

void main() {
  // Semente fixa: o desempate aleatorio nao deixa o teste instavel.
  Cpu novaCpu({int profundidade = 5}) =>
      Cpu(profundidade: profundidade, aleatorio: Random(7));

  test('fecha o proprio alinhamento quando pode vencer', () {
    final tabuleiro = Tabuleiro()
      ..soltarFicha(0, Player.cpu)
      ..soltarFicha(1, Player.cpu)
      ..soltarFicha(2, Player.cpu);

    expect(novaCpu().escolherColuna(tabuleiro), 3);
  });

  test('bloqueia o alinhamento do humano', () {
    final tabuleiro = Tabuleiro()
      ..soltarFicha(1, Player.humano)
      ..soltarFicha(2, Player.humano)
      ..soltarFicha(3, Player.humano);

    final escolha = novaCpu().escolherColuna(tabuleiro);
    expect(escolha, anyOf(0, 4));
  });

  test('vencer vale mais do que bloquear', () {
    final tabuleiro = Tabuleiro()
      // CPU com tres na vertical da coluna 6.
      ..soltarFicha(6, Player.cpu)
      ..soltarFicha(6, Player.cpu)
      ..soltarFicha(6, Player.cpu)
      // Humano com tres na horizontal da linha de baixo.
      ..soltarFicha(1, Player.humano)
      ..soltarFicha(2, Player.humano)
      ..soltarFicha(3, Player.humano);

    expect(novaCpu().escolherColuna(tabuleiro), 6);
  });

  test('nao joga em coluna cheia', () {
    final tabuleiro = Tabuleiro();
    for (var coluna = 0; coluna < Tabuleiro.colunas - 1; coluna++) {
      for (var i = 0; i < Tabuleiro.linhas; i++) {
        tabuleiro.soltarFicha(coluna, i.isEven ? Player.humano : Player.cpu);
      }
    }

    expect(novaCpu(profundidade: 3).escolherColuna(tabuleiro), 6);
  });

  test('devolve null quando o tabuleiro esta cheio', () {
    final tabuleiro = Tabuleiro();
    for (var coluna = 0; coluna < Tabuleiro.colunas; coluna++) {
      for (var i = 0; i < Tabuleiro.linhas; i++) {
        tabuleiro.soltarFicha(coluna, i.isEven ? Player.humano : Player.cpu);
      }
    }

    expect(novaCpu(profundidade: 2).escolherColuna(tabuleiro), isNull);
  });

  test('a busca nao altera o tabuleiro recebido', () {
    final tabuleiro = Tabuleiro()
      ..soltarFicha(3, Player.humano)
      ..soltarFicha(3, Player.cpu);

    novaCpu().escolherColuna(tabuleiro);

    expect(tabuleiro.fichasJogadasPor(Player.humano), 1);
    expect(tabuleiro.fichasJogadasPor(Player.cpu), 1);
    expect(tabuleiro.em(5, 3), Player.humano);
    expect(tabuleiro.em(4, 3), Player.cpu);
  });

  test('abre na regiao central, nunca nas bordas', () {
    // Num tabuleiro vazio as colunas 2, 3 e 4 empatam nesta profundidade, e o
    // desempate e sorteado. O que importa e nao abrir na borda, que participa
    // de menos alinhamentos.
    for (final semente in [1, 3, 7, 11, 23]) {
      final escolha = Cpu(
        profundidade: 5,
        aleatorio: Random(semente),
      ).escolherColuna(Tabuleiro());

      expect(escolha, anyOf(2, 3, 4), reason: 'semente $semente');
    }
  });
}
