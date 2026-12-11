import 'package:lig4/estado/controlador_jogo.dart';
import 'package:lig4/ui/cores.dart';
import 'package:lig4/ui/tela_jogo.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const AplicativoLig4());

class AplicativoLig4 extends StatefulWidget {
  const AplicativoLig4({super.key});

  @override
  State<AplicativoLig4> createState() => _AplicativoLig4State();
}

class _AplicativoLig4State extends State<AplicativoLig4> {
  late final ControladorJogo _controlador = ControladorJogo();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Cores.tabuleiro,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Cores.fundo,
      ),
      home: TelaJogo(controlador: _controlador),
    );
  }
}
