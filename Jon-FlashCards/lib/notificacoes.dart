import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'models.dart';

/// Lembretes diários de revisão.
/// O horário e o fuso ficam nas constantes abaixo. Ajuste se quiser.
class Notificacoes {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _idLembrete =
      1; // id fixo: sempre um único lembrete agendado
  static const int _horaLembrete = 19; // lembrete às 19h
  static const String _fuso = 'America/Belem';

  /// Prepara o plugin e pede permissão. Chame uma vez, no main().
  static Future<void> iniciar() async {
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation(_fuso));
      const config = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(config);
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {
      // Se falhar, o app continua funcionando, só sem lembretes.
    }
  }

  /// Agenda UM lembrete para o próximo dia em que há cartões devidos.
  /// É chamada toda vez que os dados são salvos, então a contagem fica atual.
  static Future<void> reagendar(List<Baralho> baralhos) async {
    try {
      await _plugin.cancel(_idLembrete);

      final cartoes = baralhos.expand((b) => b.cartoes).toList();
      if (cartoes.isEmpty) return;

      // Primeiro candidato: hoje, ou amanhã se o horário de hoje já passou.
      final agora = DateTime.now();
      var dia = DateTime(agora.year, agora.month, agora.day);
      if (agora.hour >= _horaLembrete) {
        dia = dia.add(const Duration(days: 1));
      }

      // Quantos cartões estão devidos até determinado dia (SM-2).
      int devidosAte(DateTime d) =>
          cartoes.where((c) => !c.proximaRevisao.isAfter(d)).length;

      // Se nenhum cartão está devido nesse dia, vai para a próxima revisão.
      if (devidosAte(dia) == 0) {
        final futuras =
            cartoes.map((c) => c.proximaRevisao).where((d) => d.isAfter(dia));
        if (futuras.isEmpty) return;
        dia = futuras.reduce((a, b) => a.isBefore(b) ? a : b);
      }
      final quantidade = devidosAte(dia);
      final palavra = quantidade == 1 ? 'cartão' : 'cartões';

      final quando = tz.TZDateTime(
        tz.local,
        dia.year,
        dia.month,
        dia.day,
        _horaLembrete,
      );

      const detalhes = NotificationDetails(
        android: AndroidNotificationDetails(
          'revisoes',
          'Revisões',
          channelDescription: 'Lembretes de cartões para revisar',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      await _plugin.zonedSchedule(
        _idLembrete,
        'Hora de revisar 📚',
        'Você tem $quantidade $palavra para revisar.',
        quando,
        detalhes,
        // "inexact" não exige permissão especial de alarme exato
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Falha de notificação não deve travar o app.
    }
  }
}
