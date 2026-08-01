/// Experimental prototype: special background image for a single calendar day.
/// Remove or extend when evaluating whether this feature fits Vamos.
class CalendarTileBackgroundDemo {
  CalendarTileBackgroundDemo._();

  static const String assetPath = 'assets/images/calendar/1222.jpg';

  /// Demo day for the tile background prototype (27 July).
  static bool isDemoDay(DateTime day) => day.month == 7 && day.day == 27;
}
