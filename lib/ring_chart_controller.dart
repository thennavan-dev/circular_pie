import 'package:flutter/material.dart';

class RingChartController extends ChangeNotifier {
  double _rotation = 0.0;
  int? _highlightedIndex;

  double get rotation => _rotation;
  int? get highlightedIndex => _highlightedIndex;

  void setRotation(double r) {
    _rotation = r;
    notifyListeners();
  }

  void setHighlight(int? index) {
    if (_highlightedIndex == index) return;
    _highlightedIndex = index;
    notifyListeners();
  }

  void clearHighlight() => setHighlight(null);
}
