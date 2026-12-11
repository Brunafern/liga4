import 'package:lig4/models/situacao_partida.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class RepositorioPlacar {
  Future<Placar> carregar();
  Future<void> salvar(Placar placar);
}

class RepositorioPlacarPreferencias implements RepositorioPlacar {
  static const _chaveHumano = 'vitorias_humano';
  static const _chaveCpu = 'vitorias_cpu';
  static const _chaveEmpates = 'empates';

  @override
  Future<Placar> carregar() async {
    final preferencias = await SharedPreferences.getInstance();
    return Placar(
      vitoriasDoHumano: preferencias.getInt(_chaveHumano) ?? 0,
      vitoriasDaCpu: preferencias.getInt(_chaveCpu) ?? 0,
      empates: preferencias.getInt(_chaveEmpates) ?? 0,
    );
  }

  @override
  Future<void> salvar(Placar placar) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setInt(_chaveHumano, placar.vitoriasDoHumano);
    await preferencias.setInt(_chaveCpu, placar.vitoriasDaCpu);
    await preferencias.setInt(_chaveEmpates, placar.empates);
  }
}

class RepositorioPlacarEmMemoria implements RepositorioPlacar {
  Placar _placar = const Placar();

  @override
  Future<Placar> carregar() async => _placar;

  @override
  Future<void> salvar(Placar placar) async => _placar = placar;
}
