import 'package:material_ui/material_ui.dart';
import 'package:lig4/models/player.dart';

/// Paleta do jogo. O enunciado fixa vermelho para o humano e azul para a CPU.
abstract final class Cores {
  static const Color vermelho = Color(0xFFD32F2F);
  static const Color vermelhoEscuro = Color(0xFF8E1B1B);
  static const Color azul = Color(0xFF1565C0);
  static const Color azulEscuro = Color(0xFF0B3C71);

  static const Color tabuleiro = Color(0xFF26418F);
  static const Color tabuleiroEscuro = Color(0xFF192F6A);
  static const Color casaVazia = Color(0xFF13214A);
  static const Color fundo = Color(0xFF0C1736);

  static Color de(Player jogador) => switch (jogador) {
    Player.humano => vermelho,
    Player.cpu => azul,
  };

  static Color bordaDe(Player jogador) => switch (jogador) {
    Player.humano => vermelhoEscuro,
    Player.cpu => azulEscuro,
  };
}
