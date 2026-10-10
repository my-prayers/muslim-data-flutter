import 'package:muslim_data_flutter/muslim_data_flutter.dart';
import 'package:muslim_data_flutter/src/data/database/muslim_dao.dart';
import 'package:muslim_data_flutter/src/data/models/prayer_times/calculated_prayer_time.dart';
import 'package:muslim_data_flutter/src/repository/muslim_repository.dart';
import 'package:muslim_data_flutter/src/utils/date_utils.dart';

/// Repository for accessing prayer time data.
class PrayerTimeRepository extends MuslimRepository {
  PrayerTimeRepository._internal({super.dbDao});

  static PrayerTimeRepository? _instance;

  factory PrayerTimeRepository({MuslimDao? dao}) {
    _instance ??= PrayerTimeRepository._internal(dbDao: dao);
    return _instance!;
  }

  /// Get prayer times for the specified [location], [date], and [attribute].
  Future<PrayerTime?> getPrayerTimes({
    required Location location,
    required DateTime date,
    required PrayerAttribute attribute,
    bool useFixedPrayer = true,
  }) async {
    try {
      PrayerTime? prayerTime;

      if (location.hasFixedPrayerTime && useFixedPrayer) {
        final fixedPrayer = await dbDao.getPrayerTimes(
          location.prayerDependentId ?? location.id,
          date,
        );
        if (fixedPrayer == null) return null;

        prayerTime = _adjustDST(fixedPrayer);
      } else {
        prayerTime = CalculatedPrayerTime(
          attribute,
        ).getPrayerTimes(location, date);
      }

      prayerTime = _applyOffset(prayerTime!, attribute.offset);
      return prayerTime;
    } catch (e) {
      return null;
    }
  }

  /// Applies the given list of [offsets] to the prayer times.
  PrayerTime _applyOffset(PrayerTime prayer, List<int> offsets) {
    return prayer.copyWith(
      fajr: prayer.fajr.add(Duration(minutes: offsets[0])),
      sunrise: prayer.sunrise.add(Duration(minutes: offsets[1])),
      dhuhr: prayer.dhuhr.add(Duration(minutes: offsets[2])),
      asr: prayer.asr.add(Duration(minutes: offsets[3])),
      maghrib: prayer.maghrib.add(Duration(minutes: offsets[4])),
      isha: prayer.isha.add(Duration(minutes: offsets[5])),
    );
  }

  /// Fixed prayer times are stored in standard time, so each one moves an
  /// hour forward when Daylight Saving Time (DST) is in effect at that time.
  PrayerTime _adjustDST(PrayerTime prayer) {
    return prayer.copyWith(
      fajr: _adjustTimeForDST(prayer.fajr),
      sunrise: _adjustTimeForDST(prayer.sunrise),
      dhuhr: _adjustTimeForDST(prayer.dhuhr),
      asr: _adjustTimeForDST(prayer.asr),
      maghrib: _adjustTimeForDST(prayer.maghrib),
      isha: _adjustTimeForDST(prayer.isha),
    );
  }

  /// Checks each time rather than the whole date, since on the day the
  /// clocks change, midnight and the prayers fall on opposite sides of it.
  DateTime _adjustTimeForDST(DateTime time) {
    return time.isDst() ? time.add(const Duration(hours: 1)) : time;
  }
}
