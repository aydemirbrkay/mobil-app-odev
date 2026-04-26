import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const ScientificCalculatorApp());
}

class ScientificCalculatorApp extends StatelessWidget {
  const ScientificCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scientific Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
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
  String _expression = '';
  String _result = '0';

  static const Color _funcColor = Color(0xFF6E8794);
  static const Color _numberColor = Color(0xFF1F1F1F);
  static const Color _operatorColor = Color(0xFFFF9500);
  static const Color _clearColor = Color(0xFFFF3B30);
  static const Color _equalsColor = Color(0xFF34C759);

  void _onTokenPressed(String token) {
    setState(() {
      _expression += token;
    });
  }

  void _onClear() {
    setState(() {
      _expression = '';
      _result = '0';
    });
  }

  void _onBackspace() {
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _onEquals() {
    if (_expression.isEmpty) return;
    try {
      final value = _evaluate(_expression);
      setState(() {
        _result = _formatResult(value);
      });
    } catch (_) {
      setState(() {
        _result = 'Error';
      });
    }
  }

  double _evaluate(String raw) {
    String input = raw.replaceAll('×', '*').replaceAll('÷', '/');
    input = _convertTrigToRadians(input);

    final parser = GrammarParser();
    final exp = parser.parse(input);
    final cm = ContextModel()
      ..bindVariable(Variable('pi'), Number(math.pi))
      ..bindVariable(Variable('e'), Number(math.e));
    return exp.evaluate(EvaluationType.REAL, cm) as double;
  }

  String _convertTrigToRadians(String input) {
    const funcs = ['sin', 'cos', 'tan'];
    String result = input;
    for (final fn in funcs) {
      int searchFrom = 0;
      while (true) {
        final start = result.indexOf('$fn(', searchFrom);
        if (start == -1) break;
        if (start > 0) {
          final prev = result[start - 1];
          if (RegExp(r'[A-Za-z]').hasMatch(prev)) {
            searchFrom = start + 1;
            continue;
          }
        }
        final argStart = start + fn.length + 1;
        int depth = 1;
        int j = argStart;
        while (j < result.length && depth > 0) {
          final c = result[j];
          if (c == '(') {
            depth++;
          } else if (c == ')') {
            depth--;
            if (depth == 0) break;
          }
          j++;
        }
        if (depth != 0) break;
        final inner = result.substring(argStart, j);
        final replacement = '$fn(($inner)*pi/180)';
        result = result.substring(0, start) +
            replacement +
            result.substring(j + 1);
        searchFrom = start + replacement.length;
      }
    }
    return result;
  }

  String _formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var s = value.toStringAsPrecision(12);
    if (s.contains('.') && !s.contains('e')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildDisplay()),
            const Divider(height: 1, color: Colors.white24),
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Scientific Calculator',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.bottomRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomRight,
                child: Text(
                  _expression,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.bottomRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomRight,
              child: Text(
                _result,
                key: const ValueKey('result'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.w400,
                ),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          _row([
            _btn('sin(', _funcColor, () => _onTokenPressed('sin(')),
            _btn('cos(', _funcColor, () => _onTokenPressed('cos(')),
            _btn('tan(', _funcColor, () => _onTokenPressed('tan(')),
            _btn('log(', _funcColor, () => _onTokenPressed('log(10,')),
          ]),
          _row([
            _btn('sqrt(', _funcColor, () => _onTokenPressed('sqrt(')),
            _btn('^', _funcColor, () => _onTokenPressed('^')),
            _btn('(', _funcColor, () => _onTokenPressed('(')),
            _btn(')', _funcColor, () => _onTokenPressed(')')),
          ]),
          _row([
            _btn('7', _numberColor, () => _onTokenPressed('7')),
            _btn('8', _numberColor, () => _onTokenPressed('8')),
            _btn('9', _numberColor, () => _onTokenPressed('9')),
            _btn('+', _operatorColor, () => _onTokenPressed('+')),
          ]),
          _row([
            _btn('4', _numberColor, () => _onTokenPressed('4')),
            _btn('5', _numberColor, () => _onTokenPressed('5')),
            _btn('6', _numberColor, () => _onTokenPressed('6')),
            _btn('×', _operatorColor, () => _onTokenPressed('×')),
          ]),
          _row([
            _btn('1', _numberColor, () => _onTokenPressed('1')),
            _btn('2', _numberColor, () => _onTokenPressed('2')),
            _btn('3', _numberColor, () => _onTokenPressed('3')),
            _btn('-', _operatorColor, () => _onTokenPressed('-')),
          ]),
          _row([
            _btn('0', _numberColor, () => _onTokenPressed('0')),
            _btn('.', _numberColor, () => _onTokenPressed('.')),
            _btn(
              null,
              _clearColor,
              _onBackspace,
              icon: Icons.backspace_outlined,
            ),
            _btn('÷', _operatorColor, () => _onTokenPressed('÷')),
          ]),
          _row([
            _btn('C', _clearColor, _onClear, flex: 2),
            _btn('=', _equalsColor, _onEquals, flex: 2),
          ]),
        ],
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: children),
    );
  }

  Widget _btn(
    String? label,
    Color color,
    VoidCallback onTap, {
    int flex = 1,
    IconData? icon,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
              padding: EdgeInsets.zero,
            ),
            child: icon != null
                ? Icon(icon, size: 22)
                : Text(
                    label ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
