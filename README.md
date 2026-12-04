# Lig 4

Projeto 3 da disciplina **TEC.0438 — Programação para Dispositivos Móveis**.

Jogo do Lig 4 (Connect Four) para Android e iOS, com o jogador humano contra a
CPU, feito em **Flutter / Dart**.

## Rodando

```bash
flutter pub get
flutter run
```

## Divisão do trabalho

As partes dependem uma da outra, então entram nesta ordem: 1, depois 2, depois 3.

| Parte | Responsável | O que faz | Arquivos |
|---|---|---|---|
| 1 — Base do jogo | | Tabuleiro 7×6, queda da ficha, detecção de vitória e empate, jogadores, cores, ficha e placar salvo no aparelho | `lib/models/`, `lib/dados/repositorio_placar.dart`, `lib/ui/cores.dart`, `lib/ui/widgets/ficha.dart`, `test/tabuleiro_test.dart` |
| 2 — CPU e controlador | | Jogada da CPU (minimax com poda alfa-beta), turnos, fim de partida e contagem do placar | `lib/logic/cpu.dart`, `lib/estado/controlador_jogo.dart`, `test/cpu_test.dart`, `test/controlador_jogo_test.dart` |
| 3 — Telas | | Tela do jogo, tabuleiro na tela, placar e app final | `lib/ui/tela_jogo.dart`, `lib/ui/widgets/tabuleiro_view.dart`, `lib/ui/widgets/placar_view.dart`, `lib/main.dart`, `test/tela_jogo_test.dart` |

## Estrutura

```
lib/
├── dados/      persistência do placar
├── estado/     controlador da partida
├── logic/      inteligência da CPU
├── models/     tabuleiro, jogadores, situação da partida
└── ui/         telas e componentes visuais
test/           testes automatizados
```
