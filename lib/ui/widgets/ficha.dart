import 'package:material_ui/material_ui.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/ui/cores.dart';

/// Uma casa do tabuleiro: ficha de um jogador ou buraco vazio.
class Ficha extends StatelessWidget {
  const Ficha({
    required this.ocupante,
    this.destacada = false,
    this.ultima = false,
    super.key,
  });

  /// Quem ocupa a casa, ou `null` quando ela esta vazia.
  final Player? ocupante;

  /// Faz parte da sequencia de quatro que venceu a partida.
  final bool destacada;

  /// Foi a ultima ficha jogada.
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    final jogador = ocupante;

    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: jogador == null ? Cores.casaVazia : Cores.de(jogador),
            border: Border.all(
              color: destacada
                  ? Colors.amberAccent
                  : jogador == null
                  ? Cores.tabuleiroEscuro
                  : Cores.bordaDe(jogador),
              width: destacada ? 3 : 2,
            ),
            boxShadow: [
              if (destacada)
                const BoxShadow(
                  color: Colors.amberAccent,
                  blurRadius: 10,
                  spreadRadius: 1,
                )
              else if (ultima && jogador != null)
                BoxShadow(
                  color: Cores.de(jogador).withValues(alpha: 0.6),
                  blurRadius: 8,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
