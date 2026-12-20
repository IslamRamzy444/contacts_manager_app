import 'package:injectable/injectable.dart';

/// Source of "now", injectable so time-based logic (retry back-off) is testable.
abstract class Clock {
  DateTime now();
}

@Injectable(as: Clock)
class SystemClock implements Clock {
  @override
  DateTime now() => DateTime.now();
}
