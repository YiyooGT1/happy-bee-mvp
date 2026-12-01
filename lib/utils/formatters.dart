/// Utilidades de formato para duración y fechas ISO-8601 en la UI de HappyBee.
abstract final class HappyBeeFormatters {
  static String formatDurationClock(int seconds) {
    final safeSeconds = seconds < 0 ? 0 : seconds;
    final mins = safeSeconds ~/ 60;
    final secs = safeSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  static String formatIsoDateTime(String isoString) {
    final parsed = DateTime.tryParse(isoString)?.toLocal();
    if (parsed == null) return 'Fecha desconocida';
    final dd = parsed.day.toString().padLeft(2, '0');
    final mm = parsed.month.toString().padLeft(2, '0');
    final yyyy = parsed.year.toString();
    final hh = parsed.hour.toString().padLeft(2, '0');
    final min = parsed.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min';
  }
}
