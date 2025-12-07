import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'contract_linking.dart';
import 'helloUI.dart';

void main() {
    runApp(MyApp());
}

class MyApp extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
        return ChangeNotifierProvider<ContractLinking>(
            create: (_) => ContractLinking(),
            child: MaterialApp(
                title: "Hello World",
                theme: ThemeData(
                    brightness: Brightness.dark, 
                    primaryColor: Colors.cyan[400],
                    colorScheme: ColorScheme.dark(
                        primary: Colors.cyan[400]!,
                        secondary: Colors.deepOrange[200]!,
                    ),
                ),
                home: HelloUI(),
            ),
        );
    }
}