enum Player {
  humano,
  cpu;

  String get rotulo => switch (this) {
    Player.humano => 'Voce',
    Player.cpu => 'CPU',
  };

  String get nomeDaCor => switch (this) {
    Player.humano => 'vermelho',
    Player.cpu => 'azul',
  };

  Player get oponente => switch (this) {
    Player.humano => Player.cpu,
    Player.cpu => Player.humano,
  };
}
