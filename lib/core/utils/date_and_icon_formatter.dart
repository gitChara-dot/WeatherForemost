import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Icon getIconFromCode(int? code) {
  if (code == null) {
    return Icon(Icons.question_mark);
  }
  return switch (code) {
    >= 1 && <= 5 => Icon(
      Icons.wb_sunny,
      color: Color.fromARGB(255, 255, 191, 0),
    ),
    >= 6 && <= 11 => Icon(
      Icons.wb_cloudy,
      color: Color.fromARGB(255, 184, 181, 173),
    ),
    >= 12 && <= 18 => Icon(
      Icons.umbrella_rounded,
      color: Color.fromARGB(255, 80, 146, 247),
    ),
    >= 19 && <= 29 => Icon(
      Icons.ac_unit_rounded,
      color: Color.fromARGB(255, 100, 207, 240),
    ),
    >= 33 && <= 44 => Icon(
      Icons.nights_stay,
      color: Color.fromARGB(255, 7, 26, 78),
    ),
    (_) => Icon(Icons.question_mark),
  };
}

String formatDatetime(DateTime? time) {
  if (time == null) {
    return "--:--";
  }
  return DateFormat('hh:mm a').format(time.toLocal());
}
