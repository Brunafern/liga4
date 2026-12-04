import 'package:material_ui/material_ui.dart';

void main() => runApp(const AplicativoLig4());

class AplicativoLig4 extends StatelessWidget {
  const AplicativoLig4({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      home: const Scaffold(
        body: Center(child: Text('Lig 4')),
      ),
    );
  }
}
