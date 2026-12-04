import 'package:lig4/models/player.dart';

/// Em que ponto a partida esta.
enum SituacaoPartida {
  /// Partida em andamento, aguardando a jogada da vez.
  emAndamento,

  /// Alguem alinhou quatro fichas.
  vitoria,

  /// Os 42 espacos foram preenchidos sem nenhum alinhamento.
  empate;

  bool get encerrada => this != SituacaoPartida.emAndamento;
}

/// Placar acumulado entre partidas.
class Placar {
  const Placar({this.vitoriasDoHumano = 0, this.vitoriasDaCpu = 0, this.empates = 0});

  final int vitoriasDoHumano;
  final int vitoriasDaCpu;
  final int empates;

  int get partidasJogadas => vitoriasDoHumano + vitoriasDaCpu + empates;

  int vitoriasDe(Player jogador) => switch (jogador) {
    Player.humano => vitoriasDoHumano,
    Player.cpu => vitoriasDaCpu,
  };

  Placar comVitoriaDe(Player jogador) => switch (jogador) {
    Player.humano => copiarCom(vitoriasDoHumano: vitoriasDoHumano + 1),
    Player.cpu => copiarCom(vitoriasDaCpu: vitoriasDaCpu + 1),
  };

  Placar comEmpate() => copiarCom(empates: empates + 1);

  Placar copiarCom({int? vitoriasDoHumano, int? vitoriasDaCpu, int? empates}) =>
      Placar(
        vitoriasDoHumano: vitoriasDoHumano ?? this.vitoriasDoHumano,
        vitoriasDaCpu: vitoriasDaCpu ?? this.vitoriasDaCpu,
        empates: empates ?? this.empates,
      );
}
