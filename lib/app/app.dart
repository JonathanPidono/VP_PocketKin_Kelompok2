import 'package:flutter/material.dart';

class PiaraKuApp extends StatelessWidget {
  const PiaraKuApp({
    super.key,
    required this.petListenable,
    required this.hasInitializedFirstPet,
    required this.firstNameBuilder,
    required this.shellBuilder,
  });

  final Listenable petListenable;
  final bool Function() hasInitializedFirstPet;
  final WidgetBuilder firstNameBuilder;
  final WidgetBuilder shellBuilder;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PiaraKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: ListenableBuilder(
        listenable: petListenable,
        builder: (context, _) {
          if (!hasInitializedFirstPet()) {
            return firstNameBuilder(context);
          }
          return shellBuilder(context);
        },
      ),
    );
  }
}
