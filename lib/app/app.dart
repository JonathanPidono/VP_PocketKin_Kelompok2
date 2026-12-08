import 'package:flutter/material.dart';

class PocketkinApp extends StatelessWidget {
  const PocketkinApp({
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
      title: 'Pocketkin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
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
