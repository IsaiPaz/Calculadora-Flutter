import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final ScrollController _scrollController = ScrollController();
  String display = '';
  String resultDisplay = '';

  // --- PALETA DE COLORES (VERDE HACKER/MATRIX) ---
  final Color colorBg = Colors.black;
  final Color colorNum = const Color(0xFF1E1E1E);
  final Color colorOp = const Color(0xFF00C853); // Verde vibrante
  final Color colorFunc = const Color(0xFF424242);
  final Color colorTextWhite = Colors.white;
  final Color colorTextOp = Colors.black;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        display = '';
        resultDisplay = '';
      } else if (value == 'DEL') {
        if (display.isNotEmpty) {
          display = display.substring(0, display.length - 1);
        }
      } else if (value == '=') {
        try {
          double result = ExpressionEvaluator.evaluate(display);
          if (result % 1 == 0) {
            resultDisplay = result.toInt().toString();
          } else {
            resultDisplay = result.toString();
          }
        } catch (e) {
          resultDisplay = 'Error';
        }
      } else {
        display += value;
      }
    });

    // --- CORRECCIÓN DEL SCROLL ---
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Con reverse: true, el "minScrollExtent" (0.0) es el lado DERECHO (el final visual).
        // Saltamos a 0.0 para asegurar que siempre se vea lo que estamos escribiendo.
        _scrollController.jumpTo(_scrollController.position.minScrollExtent);
      }
    });
  }

  Widget buildButton(String text, {Color? bgColor, Color? textColor, int flex = 1, OutlinedBorder? shape}) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () => onButtonPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor ?? colorNum,
            shape: shape ?? const CircleBorder(),
            padding: EdgeInsets.zero, // Padding dinámico
            elevation: 4,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: textColor ?? colorTextWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildButtonRow(List<Widget> buttons) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons,
      ),
    );
  }

  // --- LAYOUT VERTICAL ---
  Widget verticalLayout() {
    return Column(
      children: [
        buildDisplayArea(flex: 3, isLandscape: false),
        const Divider(color: Colors.grey, height: 1),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                buildButtonRow([
                  buildButton('C', bgColor: colorFunc, textColor: Colors.redAccent),
                  buildButton('(', bgColor: colorFunc),
                  buildButton(')', bgColor: colorFunc),
                  buildButton('/', bgColor: colorOp, textColor: colorTextOp),
                ]),
                buildButtonRow([
                  buildButton('7'),
                  buildButton('8'),
                  buildButton('9'),
                  buildButton('*', bgColor: colorOp, textColor: colorTextOp),
                ]),
                buildButtonRow([
                  buildButton('4'),
                  buildButton('5'),
                  buildButton('6'),
                  buildButton('-', bgColor: colorOp, textColor: colorTextOp),
                ]),
                buildButtonRow([
                  buildButton('1'),
                  buildButton('2'),
                  buildButton('3'),
                  buildButton('+', bgColor: colorOp, textColor: colorTextOp),
                ]),
                // FILA CORREGIDA: 4 botones del mismo tamaño para alineación perfecta
                buildButtonRow([
                  buildButton('0'),
                  buildButton('.'),
                  buildButton('DEL', bgColor: colorFunc, textColor: Colors.orangeAccent),
                  buildButton('=', bgColor: colorOp, textColor: colorTextOp),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- LAYOUT HORIZONTAL ---
  Widget horizontalLayout() {
    final landscapeShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(15));

    return Column(
      children: [
        buildDisplayArea(flex: 2, isLandscape: true),
        const Divider(color: Colors.grey, height: 1),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Column(
              children: [
                buildButtonRow([
                  buildButton('7', shape: landscapeShape),
                  buildButton('8', shape: landscapeShape),
                  buildButton('9', shape: landscapeShape),
                  buildButton('/', bgColor: colorOp, textColor: colorTextOp, shape: landscapeShape),
                  buildButton('C', bgColor: colorFunc, textColor: Colors.redAccent, shape: landscapeShape),
                ]),
                buildButtonRow([
                  buildButton('4', shape: landscapeShape),
                  buildButton('5', shape: landscapeShape),
                  buildButton('6', shape: landscapeShape),
                  buildButton('*', bgColor: colorOp, textColor: colorTextOp, shape: landscapeShape),
                  buildButton('DEL', bgColor: colorFunc, textColor: Colors.orangeAccent, shape: landscapeShape),
                ]),
                buildButtonRow([
                  buildButton('1', shape: landscapeShape),
                  buildButton('2', shape: landscapeShape),
                  buildButton('3', shape: landscapeShape),
                  buildButton('-', bgColor: colorOp, textColor: colorTextOp, shape: landscapeShape),
                  buildButton('(', bgColor: colorFunc, shape: landscapeShape),
                ]),
                buildButtonRow([
                  buildButton('0', shape: landscapeShape),
                  buildButton('.', shape: landscapeShape),
                  buildButton('=', bgColor: colorOp, textColor: colorTextOp, shape: landscapeShape),
                  buildButton('+', bgColor: colorOp, textColor: colorTextOp, shape: landscapeShape),
                  buildButton(')', bgColor: colorFunc, shape: landscapeShape),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDisplayArea({required int flex, required bool isLandscape}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: isLandscape ? 5 : 20),
        alignment: Alignment.bottomRight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomRight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Área Scrollable para la ecuación
              SizedBox(
                width: 800, // Ancho virtual grande para permitir scroll
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  controller: _scrollController,
                  reverse: true, // Esto alinea el texto a la derecha
                  child: Text(
                    display.isEmpty ? '0' : display,
                    style: TextStyle(
                      fontSize: isLandscape ? 40 : 160,
                      color: Colors.white,
                      fontWeight: FontWeight.w300,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                resultDisplay,
                style: TextStyle(
                  fontSize: isLandscape ? 25 : 85,
                  color: colorOp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorBg,
      body: SafeArea(
        bottom: false,
        child: OrientationBuilder(
          builder: (context, orientation) {
            return orientation == Orientation.portrait
                ? verticalLayout()
                : horizontalLayout();
          },
        ),
      ),
    );
  }
}

// --- LÓGICA MATEMÁTICA ---
class ExpressionEvaluator {
  static double evaluate(String expression) {
    try {
      if (expression.isEmpty) return 0;
      List<String> tokens = _tokenize(expression);
      List<String> rpn = _shuntingYard(tokens);
      return _evaluateRPN(rpn);
    } catch (e) {
      throw Exception("Error");
    }
  }

  static List<String> _tokenize(String input) {
    List<String> tokens = [];
    String numberBuffer = "";
    for (int i = 0; i < input.length; i++) {
      String char = input[i];
      if ("0123456789.".contains(char)) {
        numberBuffer += char;
      } else {
        if (numberBuffer.isNotEmpty) { tokens.add(numberBuffer); numberBuffer = ""; }
        if (char.trim().isNotEmpty) tokens.add(char);
      }
    }
    if (numberBuffer.isNotEmpty) tokens.add(numberBuffer);
    return tokens;
  }

  static List<String> _shuntingYard(List<String> tokens) {
    List<String> outputQueue = [];
    List<String> operatorStack = [];
    Map<String, int> precedence = {'+': 1, '-': 1, '*': 2, '/': 2};

    for (String token in tokens) {
      if (double.tryParse(token) != null) {
        outputQueue.add(token);
      } else if (token == '(') {
        operatorStack.add(token);
      } else if (token == ')') {
        while (operatorStack.isNotEmpty && operatorStack.last != '(') {
          outputQueue.add(operatorStack.removeLast());
        }
        if (operatorStack.isNotEmpty) operatorStack.removeLast();
      } else if (precedence.containsKey(token)) {
        while (operatorStack.isNotEmpty && operatorStack.last != '(' &&
            (precedence[operatorStack.last] ?? 0) >= (precedence[token] ?? 0)) {
          outputQueue.add(operatorStack.removeLast());
        }
        operatorStack.add(token);
      }
    }
    while (operatorStack.isNotEmpty) outputQueue.add(operatorStack.removeLast());
    return outputQueue;
  }

  static double _evaluateRPN(List<String> rpn) {
    List<double> stack = [];
    for (String token in rpn) {
      if (double.tryParse(token) != null) {
        stack.add(double.parse(token));
      } else {
        if (stack.length < 2) throw Exception("Error");
        double b = stack.removeLast();
        double a = stack.removeLast();
        switch (token) {
          case '+': stack.add(a + b); break;
          case '-': stack.add(a - b); break;
          case '*': stack.add(a * b); break;
          case '/':
            if (b == 0) throw Exception("División por cero");
            stack.add(a / b);
            break;
        }
      }
    }
    return stack.single;
  }
}