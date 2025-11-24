import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const Calculadora(),
    );
  }
}

class Calculadora extends StatefulWidget {
  const Calculadora({super.key});

  @override
  State<Calculadora> createState() => _CalculadoraState();
}

class _CalculadoraState extends State<Calculadora> {
  String _input = '';
  String _result = '0';

  void _buttonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _input = '';
        _result = '0';
      } else if (value == '=') {
        try {
          _result = _calculateResult(_input);
        } catch (e) {
          _result = 'Error';
        }
      } else {
        _input += value;
      }
    });
  }


  String _calculateResult(String input) {
    try {
      final expression = input.replaceAll('x', '*');
      final result = _evaluateExpression(expression);
      return result.toString();
    } catch (e) {
      return 'Error';
    }
  }

  double _evaluateExpression(String expression) {
    // Tokenizamos números y operadores
    List<String> tokens = [];
    String current = '';
    for (int i = 0; i < expression.length; i++) {
      String ch = expression[i];
      if ('0123456789.'.contains(ch)) {
        current += ch;
      } else if ('+-*/'.contains(ch)) {
        if (current.isNotEmpty) tokens.add(current);
        tokens.add(ch);
        current = '';
      }
    }
    if (current.isNotEmpty) tokens.add(current);

    //  Paso 1: Multiplicación y división
    for (int i = 0; i < tokens.length; i++) {
      if (tokens[i] == '*' || tokens[i] == '/') {
        double a = double.parse(tokens[i - 1]);
        double b = double.parse(tokens[i + 1]);
        double res = (tokens[i] == '*') ? a * b : a / b;
        tokens.replaceRange(i - 1, i + 2, [res.toString()]);
        i = 0; // reiniciar para volver a recorrer
      }
    }

    // ✅ Paso 2: Suma y resta
    double total = double.parse(tokens[0]);
    for (int i = 1; i < tokens.length; i += 2) {
      String op = tokens[i];
      double num = double.parse(tokens[i + 1]);
      if (op == '+') total += num;
      if (op == '-') total -= num;
    }

    // ✅ Resultado limpio
    if (total % 1 == 0) {
      return total.toInt().toDouble();
    }
    return double.parse(total.toStringAsFixed(2));
  }

  Widget _buildButton(String text, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.blue.shade300,
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => _buttonPressed(text),
          child: Text(
            text,
            style: const TextStyle(fontSize: 24, color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Calculadora'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _input,
                    style: const TextStyle(fontSize: 32, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _result,
                    style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: [
              Row(children: [
                _buildButton('7'),
                _buildButton('8'),
                _buildButton('9'),
                _buildButton('/', color: Colors.orange),
              ]),
              Row(children: [
                _buildButton('4'),
                _buildButton('5'),
                _buildButton('6'),
                _buildButton('x', color: Colors.orange),
              ]),
              Row(children: [
                _buildButton('1'),
                _buildButton('2'),
                _buildButton('3'),
                _buildButton('-', color: Colors.orange),
              ]),
              Row(children: [
                _buildButton('0'),
                _buildButton('C', color: Colors.red),
                _buildButton('=', color: Colors.green),
                _buildButton('+', color: Colors.orange),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
