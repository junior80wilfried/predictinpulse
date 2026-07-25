import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';

class MLService {
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  Interpreter? _priceInterpreter;
  Interpreter? _yieldInterpreter;

  Future<void> initialize() async {
    try {
      // model1 is for price prediction (v1)
      _priceInterpreter = await Interpreter.fromAsset('assets/models/model1.tflite');
      // model2 is for yield prediction (v4)
      _yieldInterpreter = await Interpreter.fromAsset('assets/models/model2.tflite');
      print('ML models loaded successfully');
    } catch (e) {
      print('Error loading ML models: $e');
    }
  }

  /// Prédit le prix basé sur une séquence de 96 caractéristiques.
  double predictPrice(List<double> features) {
    if (_priceInterpreter == null) throw Exception('Price model not initialized');
    if (features.length != 96) throw Exception('Input features must be of length 96');
    
    var output = List<double>.filled(1, 0).reshape([1, 1]);
    _priceInterpreter!.run(features.reshape([1, 96]), output);
    return (output[0][0] as double);
  }

  /// Prédit le rendement basé sur une séquence de 96 caractéristiques.
  double predictYield(List<double> features) {
    if (_yieldInterpreter == null) throw Exception('Yield model not initialized');
    if (features.length != 96) throw Exception('Input features must be of length 96');
    
    var output = List<double>.filled(1, 0).reshape([1, 1]);
    _yieldInterpreter!.run(features.reshape([1, 96]), output);
    return (output[0][0] as double);
  }

  void dispose() {
    _priceInterpreter?.close();
    _yieldInterpreter?.close();
  }
}
