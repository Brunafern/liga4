import 'package:material_ui/material_ui.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/situacao_partida.dart';
import 'package:lig4/models/tabuleiro.dart';
import 'package:lig4/ui/cores.dart';

class PlacarView extends StatelessWidget {
  const PlacarView({
    required this.placar,
    required this.tabuleiro,
    super.key,
  });

  final Placar placar;
  final Tabuleiro tabuleiro;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CartaoJogador(
            jogador: Player.humano,
            vitorias: placar.vitoriasDoHumano,
            fichasRestantes: tabuleiro.fichasRestantesDe(Player.humano),
          ),
        ),
        _Empates(quantidade: placar.empates),
        Expanded(
          child: _CartaoJogador(
            jogador: Player.cpu,
            vitorias: placar.vitoriasDaCpu,
            fichasRestantes: tabuleiro.fichasRestantesDe(Player.cpu),
          ),
        ),
      ],
    );
  }
}

class _CartaoJogador extends StatelessWidget {
  const _CartaoJogador({
    required this.jogador,
    required this.vitorias,
    required this.fichasRestantes,
  });

  final Player jogador;
  final int vitorias;
  final int fichasRestantes;

  @override
  Widget build(BuildContext context) {
    final cor = Cores.de(jogador);

    return Semantics(
      label:
          '${jogador.rotulo}, cor ${jogador.nomeDaCor}, '
          '$vitorias ${vitorias == 1 ? 'vitoria' : 'vitorias'}, '
          '$fichasRestantes fichas restantes',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: cor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cor.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: cor),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    jogador.rotulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '$vitorias',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              Text(
                '$fichasRestantes fichas',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empates extends StatelessWidget {
  const _Empates({required this.quantidade});

  final int quantidade;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Semantics(
        label: '$quantidade ${quantidade == 1 ? 'empate' : 'empates'}',
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'empates',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
              Text(
                '$quantidade',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
