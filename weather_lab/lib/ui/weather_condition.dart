import 'package:flutter/material.dart';

(String, IconData) weatherCondition(int code) => switch (code) {
  0 => ('Ясно', Icons.wb_sunny_outlined),
  1 || 2 => ('Переменная облачность', Icons.wb_cloudy_outlined),
  3 => ('Пасмурно', Icons.cloud_outlined),
  45 || 48 => ('Туман', Icons.foggy),
  51 || 53 || 55 => ('Морось', Icons.grain),
  56 || 57 => ('Ледяная морось', Icons.ac_unit),
  61 || 63 || 65 => ('Дождь', Icons.water_drop_outlined),
  66 || 67 => ('Ледяной дождь', Icons.ac_unit),
  71 || 73 || 75 || 77 || 85 || 86 => ('Снег', Icons.ac_unit),
  80 || 81 || 82 => ('Ливень', Icons.water_drop),
  95 || 96 || 99 => ('Гроза', Icons.thunderstorm_outlined),
  _ => ('Нет описания', Icons.cloud_outlined),
};
