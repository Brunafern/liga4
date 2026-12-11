import 'package:flutter/foundation.dart';
import 'package:lig4/dados/repositorio_placar.dart';
import 'package:lig4/logic/cpu.dart';
import 'package:lig4/models/player.dart';
import 'package:lig4/models/posicao.dart';
import 'package:lig4/models/situacao_partida.dart';
import 'package:lig4/models/tabuleiro.dart';

class ControladorJogo extends ChangeNotifier {
  ControladorJogo({RepositorioPlacar? repositorio, Cpu? cpu})
    : _repositorio = repositorio ?? RepositorioPlacarPreferencias(),
      _cpu = cpu ?? Cpu();

  static const Duration pausaDaCpu = Duration(milliseconds: 450);

  final RepositorioPlacar _repositorio;
  final Cpu _cpu;

  final Tabuleiro _tabuleiro = Tabuleiro();

  Player _vezDe = Player.humano;
  SituacaoPartida _situacao = SituacaoPartida.emAndamento;
  Player? _vencedor;
  List<Posicao> _linhaVencedora = const [];
  Posicao? _ultimaFicha;
  Placar _placar = const Placar();
  bool _cpuPensando = false;

  int _partidaAtual = 0;

  Tabuleiro get tabuleiro => _tabuleiro;
  Player get vezDe => _vezDe;
  SituacaoPartida get situacao => _situacao;
  Player? get vencedor => _vencedor;
  List<Posicao> get linhaVencedora => _linhaVencedora;
  Posicao? get ultimaFicha => _ultimaFicha;
  Placar get placar => _placar;
  bool get cpuPensando => _cpuPensando;

  bool get aguardandoHumano =>
      !_situacao.encerrada && _vezDe == Player.humano && !_cpuPensando;

  bool podeJogarNa(int coluna) =>
      aguardandoHumano && _tabuleiro.colunaDisponivel(coluna);

  Future<void> carregarPlacar() async {
    _placar = await _repositorio.carregar();
    notifyListeners();
  }

  Future<void> jogarNaColuna(int coluna) async {
    if (!podeJogarNa(coluna)) return;

    _registrarJogada(coluna, Player.humano);
    notifyListeners();

    if (_situacao.encerrada) {
      await _encerrarPartida();
      return;
    }

    await _jogarPelaCpu();
  }

  Future<void> _jogarPelaCpu() async {
    final partida = _partidaAtual;

    _cpuPensando = true;
    notifyListeners();

    await Future<void>.delayed(pausaDaCpu);

    if (partida != _partidaAtual) return;

    final coluna = _cpu.escolherColuna(_tabuleiro);
    if (coluna != null) {
      _registrarJogada(coluna, Player.cpu);
    }

    _cpuPensando = false;
    notifyListeners();

    if (_situacao.encerrada) await _encerrarPartida();
  }

  void _registrarJogada(int coluna, Player jogador) {
    final posicao = _tabuleiro.soltarFicha(coluna, jogador);
    if (posicao == null) return;

    _ultimaFicha = posicao;

    final vencedora = _tabuleiro.linhaVencedoraEm(posicao);
    if (vencedora != null) {
      _situacao = SituacaoPartida.vitoria;
      _vencedor = jogador;
      _linhaVencedora = vencedora;
      return;
    }

    if (_tabuleiro.estaCheio) {
      _situacao = SituacaoPartida.empate;
      return;
    }

    _vezDe = jogador.oponente;
  }

  Future<void> _encerrarPartida() async {
    _placar = switch (_situacao) {
      SituacaoPartida.vitoria => _placar.comVitoriaDe(_vencedor!),
      SituacaoPartida.empate => _placar.comEmpate(),
      SituacaoPartida.emAndamento => _placar,
    };

    await _repositorio.salvar(_placar);
    notifyListeners();
  }

  void novaPartida() {
    _partidaAtual++;
    _tabuleiro.limpar();
    _vezDe = Player.humano;
    _situacao = SituacaoPartida.emAndamento;
    _vencedor = null;
    _linhaVencedora = const [];
    _ultimaFicha = null;
    _cpuPensando = false;
    notifyListeners();
  }

  Future<void> zerarPlacar() async {
    _placar = const Placar();
    await _repositorio.salvar(_placar);
    notifyListeners();
  }
}
