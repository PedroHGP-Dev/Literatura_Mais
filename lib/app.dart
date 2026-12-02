import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/catalogo_repository.dart';
import 'data/repositories/questoes_repository.dart';
import 'presentation/pages/home/home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.catalogo, this.questoes});

  final CatalogoRepository? catalogo;
  final QuestoesRepository? questoes;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Literatura+',
      theme: appTheme,
      home: HomePage(
        catalogo: catalogo ?? CatalogoRepository(),
        questoes: questoes ?? QuestoesRepository(),
      ),
    );
  }
}
