import 'dart:math';

List<double> hannWindow(int n) =>
    List.generate(n, (i) => 0.5 * (1 - cos(2 * pi * i / (n - 1))));
