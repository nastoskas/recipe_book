import 'package:flutter/material.dart';

class RandomRecipeButton extends StatelessWidget {
  const RandomRecipeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.casino),
      tooltip: 'Random recipe of the day',
      onPressed: () => Navigator.pushNamed(context, '/recipe'),
    );
  }
}