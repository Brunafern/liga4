import 'package:material_ui/material_ui.dart';
import 'package:lig4/models/posicao.dart';
import 'package:lig4/models/tabuleiro.dart';
import 'package:lig4/ui/cores.dart';
import 'package:lig4/ui/widgets/ficha.dart';

class TabuleiroView extends StatelessWidget {
  const TabuleiroView({
    required this.tabuleiro,
    required this.linhaVencedora,
    required this.ultimaFicha,
    required this.aoTocarColuna,
    required this.colunaHabilitada,
    super.key,
  });

  final Tabuleiro tabuleiro;
  final List<Posicao> linhaVencedora;
  final Posicao? ultimaFicha;
  final void Function(int coluna) aoTocarColuna;
  final bool Function(int coluna) colunaHabilitada;

  @override
  Widget build(BuildContext context) {
    final vencedoras = linhaVencedora.toSet();

    return AspectRatio(
      aspectRatio: Tabuleiro.colunas / Tabuleiro.linhas,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Cores.tabuleiro,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Cores.tabuleiroEscuro, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              for (var coluna = 0; coluna < Tabuleiro.colunas; coluna++)
                Expanded(
                  child: _Coluna(
                    indice: coluna,
                    tabuleiro: tabuleiro,
                    vencedoras: vencedoras,
                    ultimaFicha: ultimaFicha,
                    habilitada: colunaHabilitada(coluna),
                    aoTocar: aoTocarColuna,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Coluna extends StatelessWidget {
  const _Coluna({
    required this.indice,
    required this.tabuleiro,
    required this.vencedoras,
    required this.ultimaFicha,
    required this.habilitada,
    required this.aoTocar,
  });

  final int indice;
  final Tabuleiro tabuleiro;
  final Set<Posicao> vencedoras;
  final Posicao? ultimaFicha;
  final bool habilitada;
  final void Function(int coluna) aoTocar;

  @override
  Widget build(BuildContext context) {
    final numeroDaColuna = indice + 1;
    final livre = tabuleiro.colunaDisponivel(indice);

    return Semantics(
      button: true,
      enabled: habilitada,
      label: livre
          ? 'Jogar na coluna $numeroDaColuna'
          : 'Coluna $numeroDaColuna cheia',
      child: InkWell(
        onTap: habilitada ? () => aoTocar(indice) : null,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            for (var linha = 0; linha < Tabuleiro.linhas; linha++)
              Expanded(
                child: Ficha(
                  ocupante: tabuleiro.em(linha, indice),
                  destacada: vencedoras.contains(Posicao(linha, indice)),
                  ultima: ultimaFicha == Posicao(linha, indice),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
