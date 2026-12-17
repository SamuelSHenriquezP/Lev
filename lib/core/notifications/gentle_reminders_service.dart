import 'package:flutter/services.dart';
import 'package:lev/core/storage/local_storage_service.dart';

/// Servicio puente offline para programar recordatorios diarios gentiles en Android.
class GentleRemindersService {
  static const MethodChannel _channel = MethodChannel('com.lev.lev/reminders');

  /// Guarda y sincroniza con el sistema operativo la configuración de pausas amables.
  static Future<void> applyConfig({
    required bool enabled,
    int hour = 20,
    int minute = 0,
  }) async {
    final current = Map<String, dynamic>.from(LocalStorageService.getGentleReminders());
    current['enabled'] = enabled;
    current['hour'] = hour;
    current['minute'] = minute;
    await LocalStorageService.saveGentleReminders(current);

    try {
      if (enabled) {
        await _channel.invokeMethod('scheduleDaily', {
          'hour': hour,
          'minute': minute,
        });
      } else {
        await _channel.invokeMethod('cancelReminders');
      }
    } on MissingPluginException {
      // Entorno de pruebas o escritorio sin canal nativo Android.
    } on PlatformException {
      // Falla silenciosa si el sistema restringe notificaciones.
    }
  }
}
