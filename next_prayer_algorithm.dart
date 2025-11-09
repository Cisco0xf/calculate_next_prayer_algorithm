
class NextPrayerData {
  final int hour;
  final int minute;
  final String nextPrayer;
  final String nextPrayerAr;

  const NextPrayerData({
    required this.hour,
    required this.minute,
    required this.nextPrayer,
    required this.nextPrayerAr,
  });

  NextPrayerData.init()
      : hour = 0,
        minute = 0,
        nextPrayer = "",
        nextPrayerAr = "";
}

class NextPrayerService extends Notifier<NextPrayerData> {
  @override
  NextPrayerData build() => NextPrayerData.init();

  // Catch this list of prayers from this array

  static final List<String> _outterPrayers = <String>[
    "Fagir",
    "Dhuhr",
    "Asr",
    "Maghrib",
    "Isha",
  ];

  // Catched prayers from the array

  static List<PrayerTimesUI> get outterPrayers {
    List<PrayerTimesUI> target = prayerTimes.where(
      (PrayerTimesUI time) {
        return _outterPrayers.contains(time.prayerEn.trim());
      },
    ).toList();

    return target;
  }

  // Prayers time from the API

  List<String> _outterTimes({required MuslimTimes times}) {
    final PrayerTimesModel allTimes = times.prayerTimes;

    final List<String> outters = <String>[
      allTimes.fajirTime,
      allTimes.dhuhrTime,
      allTimes.arsTime,
      allTimes.maghribTime,
      allTimes.ishaTime,
    ];

    // log("Outters => $outters");

    return outters;
  }

  // Convert prayer time from its format to minutes

  int _convertTimeToMinutes(String time) {
    const String pattern = ":";

    final int patternIndex = time.indexOf(pattern);

    final String h = time.substring(0, patternIndex);
    final String m = time.substring(patternIndex + 1);

    final int hour = int.parse(h);
    final int minutes = int.parse(m);

    final int hInM = hour * 60;

    final int totalMinutes = hInM + minutes;

    return totalMinutes;
  }

  // Get the List of times in minutes

  List<int> _convertedPrayerTimes(MuslimTimes times) {
    List<int> target = [];

    final List<String> targetTimes = _outterTimes(times: times);

    for (int t = 0; t < targetTimes.length; t++) {
      final int convert = _convertTimeToMinutes(targetTimes[t]);

      target = <int>[...target, convert];
    }

    // log("Converted Outters => $target");

    return target;
  }

  // Get current time

  DateTime get _currentTime => DateTime.now();

  // ALGORITHM

  void getNextPrayerAlgorithm({
    required MuslimTimes apiTimes,
  }) {
    final int currentH = _currentTime.hour;
    final int currentM = _currentTime.minute;

    final currentTimeInM = (currentH * 60) + currentM;

    final List<int> convertedTimes = _convertedPrayerTimes(apiTimes);

    int target = 0;
    int difference = 0;

    for (int i = 0; i < convertedTimes.length; i++) {
      final int item = convertedTimes[i];

      if (currentTimeInM <= item) {
        target = i;

        difference = item - currentTimeInM;

        break;
      }

      difference = currentTimeInM - item;

      if (i == convertedTimes.length - 1) {
        const int minutesInDay = 24 * 60;

        final int fajirInM = convertedTimes.first;

        difference = (minutesInDay - currentTimeInM) + fajirInM;

        target = 0;

        break;
      }
    }

    final int remainH = difference ~/ 60;
    final int remainM = difference % 60;

    final String nextPrayerAr = outterPrayers[target].prayerAr;
    final String nextPrayer = outterPrayers[target].prayerEn;

    // log("Next Prayer is => $nextPrayer | Remain $remainH h, $remainM m | Total => $difference");

    state = NextPrayerData(
      hour: remainH,
      minute: remainM,
      nextPrayer: nextPrayer,
      nextPrayerAr: nextPrayerAr,
    );
  }
}
