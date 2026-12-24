/// The school's Dzuhur attendance, for later (CLAUDE.md feature 8).
///
/// It needs Takmir and the multimedia team. No API exists yet, so the only
/// version says it is not connected and nothing is claimed as recorded.
abstract class AttendanceSource {
  bool get isConnected;
}

class NotConnectedAttendance implements AttendanceSource {
  const NotConnectedAttendance();

  @override
  bool get isConnected => false;
}
