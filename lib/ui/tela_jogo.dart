import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:lig4/estado/controlador_jogo.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/situacao_partida.dart';
import 'package:lig4/ui/cores.dart';
import 'package:lig4/ui/widgets/placar_view.dart';
import 'package:lig4/ui/widgets/tabuleiro_view.dart';

class TelaJogo extends StatefulWidget {
  const TelaJogo({required this.controlador, super.key});

  final ControladorJogo controlador;

  @override
  State<TelaJogo> createState() => _TelaJogoState();
}

class _TelaJogoState extends State<TelaJogo> {
  @override
  void initState() {
    super.initState();
    widget.controlador.carregarPlacar();
  }

  Future<void> _confirmarZerarPlacar() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Zerar o placar?'),
        content: const Text(
          'As vitorias e os empates acumulados serao apagados. '
          'A partida atual continua como esta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('Manter placar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Zerar placar'),
          ),
        ],
      ),
    );

    if (confirmou ?? false) await widget.controlador.zerarPlacar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        title: const Text('Lig 4'),
        backgroundColor: Cores.tabuleiroEscuro,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _confirmarZerarPlacar,
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Zerar placar',
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controlador,
          builder: (context, _) {
            final controlador = widget.controlador;

            return LayoutBuilder(
              builder: (context, restricoes) => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: math.max(0, restricoes.maxHeight - 32)),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlacarView(
                            placar: controlador.placar,
                            tabuleiro: controlador.tabuleiro,
                          ),
                          const SizedBox(height: 16),
                          _Situacao(controlador: controlador),
                          const SizedBox(height: 12),
                          TabuleiroView(
                            tabuleiro: controlador.tabuleiro,
                            linhaVencedora: controlador.linhaVencedora,
                            ultimaFicha: controlador.ultimaFicha,
                            colunaHabilitada: controlador.podeJogarNa,
                            aoTocarColuna: controlador.jogarNaColuna,
                          ),
                          const SizedBox(height: 16),
                          _Acoes(controlador: controlador),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Situacao extends StatelessWidget {
  const _Situacao({required this.controlador});

  final ControladorJogo controlador;

  @override
  Widget build(BuildContext context) {
    final (texto, cor) = switch (controlador.situacao) {
      SituacaoPartida.vitoria => (
        controlador.vencedor == Player.humano
            ? 'Voce venceu! Quatro em linha.'
            : 'A CPU venceu com quatro em linha.',
        Cores.de(controlador.vencedor!),
      ),
      SituacaoPartida.empate => (
        'Empate: os 42 espacos foram preenchidos.',
        Colors.blueGrey,
      ),
      SituacaoPartida.emAndamento =>
        controlador.cpuPensando
            ? ('A CPU esta pensando...', Cores.azul)
            : ('Sua vez. Toque numa coluna.', Cores.vermelho),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (controlador.cpuPensando && !controlador.situacao.encerrada)
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          Flexible(
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Acoes extends StatelessWidget {
  const _Acoes({required this.controlador});

  final ControladorJogo controlador;

  @override
  Widget build(BuildContext context) {
    final encerrada = controlador.situacao.encerrada;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: controlador.novaPartida,
        icon: const Icon(Icons.refresh),
        label: Text(encerrada ? 'Jogar de novo' : 'Reiniciar partida'),
        style: FilledButton.styleFrom(
          backgroundColor: encerrada ? Cores.vermelho : Cores.tabuleiro,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
