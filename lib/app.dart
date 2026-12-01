import 'package:flutter/material.dart';
import 'data/repositories/catalogo_repository.dart';
import 'presentation/pages/home/home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.catalogo});

  final CatalogoRepository? catalogo;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Literatura+',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2A0845)),
        useMaterial3: true,
      ),
      home: HomePage(catalogo: catalogo ?? CatalogoRepository()),
    );
  }
}
