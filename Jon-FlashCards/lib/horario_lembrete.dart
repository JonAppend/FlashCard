import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lê o horário do lembrete diário (padrão: 19:00).
Future<TimeOfDay> lerHorarioLembrete() async {
  final prefs = await SharedPreferences.getInstance();
  return TimeOfDay(
    hour: prefs.getInt('lembrete_hora') ?? 19,
    minute: prefs.getInt('lembrete_minuto') ?? 0,
  );
}

/// Salva o horário escolhido pelo usuário.
/// Usa as mesmas chaves do notificacoes.dart, então o lembrete lê o valor certo.
Future<void> salvarHorarioLembrete(TimeOfDay horario) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('lembrete_hora', horario.hour);
  await prefs.setInt('lembrete_minuto', horario.minute);
}
