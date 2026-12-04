import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/posicao.dart';
import 'package:lig4/models/tabuleiro.dart';

void main() {
  group('dimensoes do enunciado', () {
    test('a grade tem 7 colunas por 6 linhas, 42 espacos', () {
      expect(Tabuleiro.colunas, 7);
      expect(Tabuleiro.linhas, 6);
      expect(Tabuleiro.espacos, 42);
    });

    test('cada jogador recebe 21 fichas', () {
      expect(Tabuleiro.fichasPorJogador, 21);
      final tabuleiro = Tabuleiro();
      expect(tabuleiro.fichasRestantesDe(Player.humano), 21);
      expect(tabuleiro.fichasRestantesDe(Player.cpu), 21);
    });
  });

  group('queda da ficha', () {
    test('a ficha para na linha mais baixa livre', () {
      final tabuleiro = Tabuleiro();

      expect(tabuleiro.soltarFicha(3, Player.humano), const Posicao(5, 3));
      expect(tabuleiro.soltarFicha(3, Player.cpu), const Posicao(4, 3));
      expect(tabuleiro.soltarFicha(3, Player.humano), const Posicao(3, 3));
    });

    test('empilha seis fichas e depois recusa a coluna', () {
      final tabuleiro = Tabuleiro();

      for (var i = 0; i < Tabuleiro.linhas; i++) {
        expect(tabuleiro.soltarFicha(0, Player.humano), isNotNull);
      }

      expect(tabuleiro.colunaDisponivel(0), isFalse);
      expect(tabuleiro.soltarFicha(0, Player.humano), isNull);
      expect(tabuleiro.colunasDisponiveis, [1, 2, 3, 4, 5, 6]);
    });

    test('recusa coluna fora da grade', () {
      final tabuleiro = Tabuleiro();

      expect(tabuleiro.soltarFicha(-1, Player.humano), isNull);
      expect(tabuleiro.soltarFicha(Tabuleiro.colunas, Player.humano), isNull);
    });

    test('contabiliza as fichas usadas por cada jogador', () {
      final tabuleiro = Tabuleiro()
        ..soltarFicha(0, Player.humano)
        ..soltarFicha(1, Player.humano)
        ..soltarFicha(2, Player.cpu);

      expect(tabuleiro.fichasJogadasPor(Player.humano), 2);
      expect(tabuleiro.fichasRestantesDe(Player.humano), 19);
      expect(tabuleiro.fichasRestantesDe(Player.cpu), 20);
    });
  });

  group('alinhamento vencedor', () {
    test('horizontal', () {
      final tabuleiro = Tabuleiro();
      for (var coluna = 0; coluna < 4; coluna++) {
        tabuleiro.soltarFicha(coluna, Player.humano);
      }

      final vencedora = tabuleiro.linhaVencedoraDe(Player.humano);
      expect(vencedora, hasLength(4));
      expect(vencedora!.every((p) => p.linha == 5), isTrue);
      expect(tabuleiro.linhaVencedoraDe(Player.cpu), isNull);
    });

    test('vertical', () {
      final tabuleiro = Tabuleiro();
      for (var i = 0; i < 4; i++) {
        tabuleiro.soltarFicha(2, Player.cpu);
      }

      final vencedora = tabuleiro.linhaVencedoraDe(Player.cpu);
      expect(vencedora, hasLength(4));
      expect(vencedora!.every((p) => p.coluna == 2), isTrue);
    });

    test('diagonal subindo para a direita', () {
      final tabuleiro = Tabuleiro();

      // Degraus de apoio para a diagonal se formar.
      tabuleiro.soltarFicha(1, Player.cpu);
      tabuleiro.soltarFicha(2, Player.cpu);
      tabuleiro.soltarFicha(2, Player.cpu);
      tabuleiro.soltarFicha(3, Player.cpu);
      tabuleiro.soltarFicha(3, Player.cpu);
      tabuleiro.soltarFicha(3, Player.cpu);

      tabuleiro.soltarFicha(0, Player.humano);
      tabuleiro.soltarFicha(1, Player.humano);
      tabuleiro.soltarFicha(2, Player.humano);
      tabuleiro.soltarFicha(3, Player.humano);

      expect(tabuleiro.linhaVencedoraDe(Player.humano), hasLength(4));
    });

    test('diagonal descendo para a direita', () {
      final tabuleiro = Tabuleiro();

      tabuleiro.soltarFicha(2, Player.cpu);
      tabuleiro.soltarFicha(1, Player.cpu);
      tabuleiro.soltarFicha(1, Player.cpu);
      tabuleiro.soltarFicha(0, Player.cpu);
      tabuleiro.soltarFicha(0, Player.cpu);
      tabuleiro.soltarFicha(0, Player.cpu);

      tabuleiro.soltarFicha(3, Player.humano);
      tabuleiro.soltarFicha(2, Player.humano);
      tabuleiro.soltarFicha(1, Player.humano);
      tabuleiro.soltarFicha(0, Player.humano);

      expect(tabuleiro.linhaVencedoraDe(Player.humano), hasLength(4));
    });

    test('tres fichas alinhadas nao encerram a partida', () {
      final tabuleiro = Tabuleiro();
      for (var coluna = 0; coluna < 3; coluna++) {
        tabuleiro.soltarFicha(coluna, Player.humano);
      }

      expect(tabuleiro.linhaVencedoraDe(Player.humano), isNull);
    });

    test('quatro alternadas nao formam alinhamento', () {
      final tabuleiro = Tabuleiro()
        ..soltarFicha(0, Player.humano)
        ..soltarFicha(1, Player.cpu)
        ..soltarFicha(2, Player.humano)
        ..soltarFicha(3, Player.cpu);

      expect(tabuleiro.linhaVencedoraDe(Player.humano), isNull);
      expect(tabuleiro.linhaVencedoraDe(Player.cpu), isNull);
    });
  });

  group('empate', () {
    /// Sequencia de colunas que preenche os 42 espacos sem nenhum alinhamento,
    /// com o humano comecando e os jogadores alternando a cada ficha.
    const sequenciaDeEmpate = [
      4, 3, 4, 0, 5, 6, 4, 2, 0, 3, 0, 6, 0, 3, 3, 6, 5, 2, 1, 1, 2,
      4, 6, 2, 4, 0, 5, 4, 0, 3, 6, 3, 1, 2, 6, 1, 2, 5, 5, 5, 1, 1,
    ];

    test('os 42 espacos sao preenchidos sem vencedor', () {
      final tabuleiro = Tabuleiro();

      for (final (indice, coluna) in sequenciaDeEmpate.indexed) {
        final jogador = indice.isEven ? Player.humano : Player.cpu;
        expect(
          tabuleiro.soltarFicha(coluna, jogador),
          isNotNull,
          reason: 'jogada $indice na coluna $coluna deveria ser valida',
        );
      }

      expect(tabuleiro.estaCheio, isTrue);
      expect(tabuleiro.fichasRestantesDe(Player.humano), 0);
      expect(tabuleiro.fichasRestantesDe(Player.cpu), 0);
      expect(tabuleiro.linhaVencedoraDe(Player.humano), isNull);
      expect(tabuleiro.linhaVencedoraDe(Player.cpu), isNull);
    });
  });

  group('apoio a busca da CPU', () {
    test('desfazer remove a ficha mais alta da coluna', () {
      final tabuleiro = Tabuleiro()
        ..soltarFicha(0, Player.humano)
        ..soltarFicha(0, Player.cpu);

      tabuleiro.desfazer(0);

      expect(tabuleiro.em(4, 0), isNull);
      expect(tabuleiro.em(5, 0), Player.humano);
    });

    test('copiar isola o tabuleiro original', () {
      final original = Tabuleiro()..soltarFicha(0, Player.humano);
      final copia = original.copiar()..soltarFicha(1, Player.cpu);

      expect(original.em(5, 1), isNull);
      expect(copia.em(5, 1), Player.cpu);
      expect(copia.em(5, 0), Player.humano);
    });

    test('limpar devolve o tabuleiro vazio', () {
      final tabuleiro = Tabuleiro()
        ..soltarFicha(0, Player.humano)
        ..soltarFicha(1, Player.cpu)
        ..limpar();

      expect(tabuleiro.estaCheio, isFalse);
      expect(tabuleiro.fichasJogadasPor(Player.humano), 0);
      expect(tabuleiro.fichasJogadasPor(Player.cpu), 0);
    });
  });
}
