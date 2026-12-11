import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/dados/repositorio_placar.dart';
import 'package:lig4/estado/controlador_jogo.dart';
import 'package:lig4/logic/cpu.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/situacao_partida.dart';
import 'package:lig4/models/tabuleiro.dart';
import 'package:lig4/ui/tela_jogo.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ControladorJogo controlador;

  setUp(() {
    controlador = ControladorJogo(
      repositorio: RepositorioPlacarEmMemoria(),
      cpu: Cpu(profundidade: 3, aleatorio: Random(3)),
    );
  });

  tearDown(() => controlador.dispose());

  Future<void> abrirTela(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: TelaJogo(controlador: controlador)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('abre com o placar zerado e a vez do humano', (tester) async {
    await abrirTela(tester);

    expect(find.text('Lig 4'), findsOneWidget);
    expect(find.text('Voce'), findsOneWidget);
    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('Sua vez. Toque numa coluna.'), findsOneWidget);
  });

  testWidgets('toque numa coluna faz o humano e a CPU jogarem', (tester) async {
    await abrirTela(tester);

    await tester.tap(find.bySemanticsLabel('Jogar na coluna 4'));
    await tester.pump();
    await tester.pump(ControladorJogo.pausaDaCpu);
    await tester.pumpAndSettle();

    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), 1);
    expect(controlador.tabuleiro.fichasJogadasPor(Player.cpu), 1);
  });

  testWidgets('a mensagem de vitoria aparece ao fim da partida', (tester) async {
    final semCpu = ControladorJogo(
      repositorio: RepositorioPlacarEmMemoria(),
      cpu: _CpuNaColuna(6),
    );
    addTearDown(semCpu.dispose);

    await tester.pumpWidget(MaterialApp(home: TelaJogo(controlador: semCpu)));
    await tester.pumpAndSettle();

    for (var coluna = 1; coluna <= 4; coluna++) {
      await tester.tap(find.bySemanticsLabel('Jogar na coluna $coluna'));
      await tester.pumpAndSettle();
    }

    expect(semCpu.situacao, SituacaoPartida.vitoria);
    expect(semCpu.vencedor, Player.humano);
    expect(find.text('Voce venceu! Quatro em linha.'), findsOneWidget);
    expect(find.text('Jogar de novo'), findsOneWidget);
  });

  testWidgets('o botao de reiniciar devolve o tabuleiro vazio', (tester) async {
    await abrirTela(tester);

    await tester.tap(find.bySemanticsLabel('Jogar na coluna 1'));
    await tester.pump(ControladorJogo.pausaDaCpu);
    await tester.pumpAndSettle();

    final botao = find.text('Reiniciar partida');
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();

    expect(controlador.tabuleiro.fichasJogadasPor(Player.humano), 0);
    expect(controlador.tabuleiro.fichasJogadasPor(Player.cpu), 0);
    expect(controlador.situacao, SituacaoPartida.emAndamento);
  });

  testWidgets('zerar placar pede confirmacao', (tester) async {
    await abrirTela(tester);

    await tester.tap(find.byTooltip('Zerar placar'));
    await tester.pumpAndSettle();

    expect(find.text('Zerar o placar?'), findsOneWidget);

    await tester.tap(find.text('Manter placar'));
    await tester.pumpAndSettle();

    expect(find.text('Zerar o placar?'), findsNothing);
  });
}

class _CpuNaColuna extends Cpu {
  _CpuNaColuna(this.coluna) : super(profundidade: 1);

  final int coluna;

  @override
  int? escolherColuna(Tabuleiro tabuleiro) =>
      tabuleiro.colunaDisponivel(coluna) ? coluna : null;
}
