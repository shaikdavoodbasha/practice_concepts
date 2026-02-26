import 'package:flutter/material.dart';
import 'package:my_app/myscreens/my_home.dart';
import 'package:my_app/providers/my_providers.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const FocusFlowApp());
}

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => My_Providers(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FocusFlow',
        theme: ThemeData(
          primarySwatch: Colors.red,
          fontFamily: 'FontMain',
        ),
        
        home: const My_Home(),
      ),
    );
  }
}
