import 'dart:math';

class LevelManager {
  static String getLevel(int exp) {
    int baseExp = 100;

    double growthFactor = 1.5;

    int level = 1;
    int totalExp = baseExp;

    while (exp >= totalExp && level < 99) {
      level++;
      totalExp += (baseExp * pow(growthFactor, level)).round();
    }

    return 'Level $level';
  }
}
