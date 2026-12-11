# Lig 4

Projeto 3 da disciplina **TEC.0438 — Programação para Dispositivos Móveis**.

Jogo do Lig 4 (Connect Four) para Android e iOS, com o jogador humano contra a
CPU.

## Plataforma

Implementado em **Flutter / Dart**, plataforma distinta de React Native,
conforme exigido pelo enunciado.

## Regras implementadas

| Regra do enunciado | Onde está |
|---|---|
| Grade de 7 colunas por 6 linhas, 42 espaços | `lib/models/tabuleiro.dart` |
| 21 fichas por jogador | `Tabuleiro.fichasPorJogador` |
| Humano joga de vermelho e começa a partida | `ControladorJogo` |
| CPU joga sempre de azul | `lib/ui/cores.dart` |
| O jogador escolhe a coluna; a ficha para na linha mais baixa livre | `Tabuleiro.soltarFicha` |
| Jogadores se alternam a cada ficha | `ControladorJogo` |
| Vitória com 4 alinhadas na horizontal, vertical ou diagonal | `Tabuleiro.linhaVencedoraEm` |
| Empate ao preencher os 42 espaços sem alinhamento | `SituacaoPartida.empate` |
| O aplicativo reconhece o fim da partida e indica o vencedor | `lib/ui/tela_jogo.dart` |
| Placar com o número de vitórias de cada jogador | `lib/ui/widgets/placar_view.dart` |

O placar sobrevive ao fechamento do aplicativo: fica gravado em
`SharedPreferences` no Android e em `NSUserDefaults` no iOS.

## Como a CPU joga

Busca **minimax com poda alfa-beta**, cinco jogadas à frente
(`lib/logic/cpu.dart`). A avaliação soma o valor de todas as janelas de quatro
casas do tabuleiro, dando peso maior a três fichas do que a duas e um bônus
para a coluna central, que participa de mais alinhamentos. Janelas disputadas
pelos dois jogadores valem zero, porque não podem mais fechar.

As colunas centrais são examinadas primeiro, o que faz a poda cortar mais
ramos. Quando várias jogadas empatam, uma é sorteada, para as partidas não
ficarem todas iguais.

## Estrutura

```
lib/
├── dados/      persistência do placar
├── estado/     controlador da partida
├── logic/      inteligência da CPU
├── models/     tabuleiro, jogadores, situação da partida
└── ui/         telas e componentes visuais
test/           38 testes automatizados
```

A lógica do jogo não depende de nada do Flutter: `models` e `logic` são Dart
puro, o que permite testá-los sem interface.

## Rodando

```bash
flutter pub get
flutter run                  # no dispositivo ou emulador conectado
```

## Verificação

```bash
flutter analyze              # sem problemas
flutter test                 # 38 testes
flutter build apk --release  # gera o APK
```

Os testes cobrem a queda da ficha, as quatro direções de alinhamento, o empate
com os 42 espaços preenchidos, as decisões da CPU (fechar o próprio
alinhamento, bloquear o do humano, preferir vencer a bloquear), a alternância
de turnos, a contagem do placar e a tela.

## Acessibilidade

Cada coluna é anunciada como botão, com o número e o estado. O placar é lido
como um texto único por jogador, incluindo a cor, para não soltar números sem
contexto.
