/// Os dois jogadores da partida.
///
/// O enunciado fixa as cores: o humano joga de vermelho e comeca a partida,
/// a CPU joga de azul.
enum Player {
  humano,
  cpu;

  /// Nome exibido na interface.
  String get rotulo => switch (this) {
    Player.humano => 'Voce',
    Player.cpu => 'CPU',
  };

  /// Nome da cor, usado em mensagens e em rotulos de acessibilidade.
  String get nomeDaCor => switch (this) {
    Player.humano => 'vermelho',
    Player.cpu => 'azul',
  };

  /// O jogador da vez seguinte.
  Player get oponente => switch (this) {
    Player.humano => Player.cpu,
    Player.cpu => Player.humano,
  };
}
