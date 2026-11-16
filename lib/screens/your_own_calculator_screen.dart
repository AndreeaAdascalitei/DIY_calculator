import 'package:flutter/material.dart';

import 'dart:math';

import '../utilities/button_values.dart';

class YourOwnCalculatorScreen extends StatefulWidget {
  const YourOwnCalculatorScreen({super.key});

  @override
  State<YourOwnCalculatorScreen> createState() =>
      _YourOwnCalculatorScreenState();
}

class _YourOwnCalculatorScreenState extends State<YourOwnCalculatorScreen> {
  final preCalculate = ValueNotifier<String>("0");

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // ----- OUTPUT -----
            Expanded(
              child: SingleChildScrollView(
                reverse: true,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: ValueListenableBuilder(
                    valueListenable: preCalculate,
                    builder: (context, preCalculate, child) {
                      return Text(
                        preCalculate == "0" ? "0" : preCalculate,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.end,
                      );
                    },
                  ),
                ),
              ),
            ),

            // ----- INPUT -----
            Wrap(
              children: Btn.buttonValues
                  .map(
                    (value) => SizedBox(
                      width: value == Btn.n0
                          ? (screenSize.width / 2)
                          : (screenSize.width / 4),
                      height: screenSize.width / 5,
                      child: buildButton(value),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  bool isCharacterOperand(value) {
    if (value == Btn.per) return true;
    if (value == Btn.multiply) return true;
    if (value == Btn.divide) return true;
    if (value == Btn.add) return true;
    if (value == Btn.subtract) return true;

    return false;
  }

  void onButtonTap(String value) {
    var lastCharacter =
        preCalculate.value[max(0, preCalculate.value.length - 1)];
    final currentNumber = RegExp(r'[\d.]*$')
        .firstMatch(preCalculate.value)!
        .group(0)!;

    //----- CLEAR everything -----
    if (value == Btn.clr) {
      preCalculate.value = "0";
      return;
    }

    // ----- DELETE last character -----
    if (value == Btn.del) {
      preCalculate.value = preCalculate.value.length <= 1
          ? "0"
          : preCalculate.value.substring(0, preCalculate.value.length - 1);
      return;
    }

    // ----- CALCULATE -----
    if (value == Btn.calculate) {
      //TODO calculate
      return;
    }

    // ----- DECIMAL checking -----
    if (value == Btn.dot) {
      if (currentNumber.contains('.')) return;
      preCalculate.value = currentNumber.isEmpty
          ? '${preCalculate.value}0.'
          : '${preCalculate.value}.';
      return;
    }

    // ----- OPERATOR -----
    if (isCharacterOperand(value) &&
        (lastCharacter == Btn.dot || isCharacterOperand(lastCharacter))) {
      // delete the '.' or operator
      preCalculate.value = preCalculate.value.substring(
        0,
        preCalculate.value.length - 1,
      );
    }

    // ----- DIGIT of current number -----
    if ((currentNumber == "0") && (preCalculate.value != "0")) {
      // delete the lonely '0' so we don't have 2+07
      preCalculate.value = preCalculate.value.substring(
        0,
        preCalculate.value.length - 1,
      );
    }
    preCalculate.value += value;
  }

  Color getButtonColor(value) {
    return [Btn.del, Btn.clr].contains(value)
        ? Colors.blueGrey
        : [
            Btn.per,
            Btn.multiply,
            Btn.add,
            Btn.subtract,
            Btn.divide,
            Btn.calculate,
          ].contains(value)
        ? Colors.orange
        : Colors.black87;
  }

  Widget buildButton(String value) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: getButtonColor(value),
        clipBehavior: Clip.hardEdge,
        shape: OutlineInputBorder(
          //borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(100),
        ),
        child: InkWell(
          onTap: () => onButtonTap(value),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ),
        ),
      ),
    );
  }
}
