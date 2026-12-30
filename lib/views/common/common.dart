import 'package:flutter/widgets.dart' show Locale;
import 'package:intl/intl.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/l10n/app_localizations.dart';

// Không có BuildContext nên tra bản dịch theo ngôn ngữ đang dùng.
AppLocalizations _l() => lookupAppLocalizations(Locale(appLang));

String getTime(int value, {String formatStr = "hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.format(
      DateTime.fromMillisecondsSinceEpoch(value * 60 * 1000, isUtc: true));
}

String getStringDateToOtherFormate(String dateStr,
    {String inputFormatStr = "dd/MM/yyyy hh:mm aa",
    String outFormatStr = "hh:mm a"}) {
  var format = DateFormat(outFormatStr);
  return format.format(stringToDate(dateStr, formatStr: inputFormatStr));
}

DateTime stringToDate(String dateStr, {String formatStr = "hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.parse(dateStr);
}

DateTime dateToStartDate(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

String dateToString(DateTime date, {String formatStr = "dd/MM/yyyy hh:mm a"}) {
  var format = DateFormat(formatStr);
  return format.format(date);
}

String getDayTitle(String dateStr, {String formatStr = "dd/MM/yyyy hh:mm a"} ) {
  var date = stringToDate(dateStr, formatStr: formatStr);

  if (date.isToday) {
    return _l().kitCommonToday;
  } else if (date.isTomorrow) {
    return _l().kitCommonTomorrow;
  } else if (date.isYesterday) {
    return _l().kitCommonYesterday;
  } else {
    var outFormat = DateFormat("E", appLang);
    return outFormat.format(date) ;
  }
}

extension DateHelpers on DateTime {
  bool get isToday {
    return DateTime(year, month, day).difference(DateTime.now()).inDays == 0;
  }

  bool get isYesterday {
    return DateTime(year, month, day).difference(DateTime.now()).inDays == -1;
  }

  bool get isTomorrow {
    return DateTime(year, month, day).difference(DateTime.now()).inDays == 1;
  }
}
