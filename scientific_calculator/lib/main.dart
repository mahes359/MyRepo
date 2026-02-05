import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(    
          seedColor: const Color.fromARGB(255, 75, 10, 255),
          brightness: Brightness.dark,
        ),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String input = "";
  String output = "0";
  List<String> history = [];

  void buttonPressed(String text) {
    setState(() {
      if (text == "C") {
        input = "";
        output = "0";
      } else if (text == "=") {
        calculate();
      } else {
        input += text;
      }
    });
  }

  void calculate() {
    try {
      final processedInput = input
          .replaceAll("×", "*")
          .replaceAll("÷", "/")
          .replaceAll("√", "sqrt");

      final exp = Parser().parse(processedInput);
      final result = exp.evaluate(EvaluationType.REAL, ContextModel());

      setState(() {
        output = result.toString();
        history.insert(0, "$input = $output");
      });
    } catch (_) {
      setState(() => output = "Error");
    }
  }

  Widget calcButton(String text, {Color? bg, bool isOperator = false}) {
    return Material(
      elevation: isOperator ? 6 : 2,
      borderRadius: BorderRadius.circular(20),
      color: bg ?? Theme.of(context).colorScheme.surface,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => buttonPressed(text),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: isOperator ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  void showHistory() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Column(
        children: [
          const Text(
            "History",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: history.isEmpty
                ? const Center(child: Text("No history yet"))
                : ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (_, i) => ListTile(
                      title: Text(history[i]),
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          input = history[i].split(" = ")[0];
                        });
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scientific Calculator"),
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: showHistory),
        ],
      ),

      // 🌈 Gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // 🪟 Glass-style display
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    height: 120,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    alignment: Alignment.centerRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          input,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          output,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 🔘 Buttons
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.1,
                  children: [
                    calcButton("sin"),
                    calcButton("cos"),
                    calcButton("tan"),
                    calcButton("log"),

                    calcButton("√"),
                    calcButton("^"),
                    calcButton("("),
                    calcButton(")"),

                    calcButton("7"),
                    calcButton("8"),
                    calcButton("9"),
                    calcButton("÷", bg: cs.primary, isOperator: true),

                    calcButton("4"),
                    calcButton("5"),
                    calcButton("6"),
                    calcButton("×", bg: cs.primary, isOperator: true),

                    calcButton("1"),
                    calcButton("2"),
                    calcButton("3"),
                    calcButton("-", bg: cs.primary, isOperator: true),

                    calcButton("."),
                    calcButton("0"),
                    calcButton("C", bg: cs.error, isOperator: true),
                    calcButton("+", bg: cs.primary, isOperator: true),

                    calcButton("=", bg: Colors.green, isOperator: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
