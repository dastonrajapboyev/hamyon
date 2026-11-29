// =============================================================================
// clock.dart - VAQT MANBAI VA OY ORALIG'I
// =============================================================================

/// Hozirgi vaqtni beruvchi funksiya. Ilovada `DateTime.now`, testda qat'iy
/// vaqt (`() => DateTime.utc(2026, 11, 29)`).
//
// `typedef` - tipga nom berish (TS'dagi `type Clock = () => Date`).
typedef Clock = DateTime Function();

/// Vaqt oralig'i: `start` kiradi, `end` kirmaydi (`[start, end)`).
typedef DateRange = ({DateTime start, DateTime end});

/// `moment` tushgan oyning oralig'i, foydalanuvchining LOKAL vaqtida.
//
// Nega lokal? "Noyabr" Toshkentda 1-noyabr 00:00 (UTC+5) da boshlanadi,
// UTC bo'yicha esa 31-oktabr 19:00 da. Foydalanuvchi o'z oyini ko'rishi
// kerak. Bazaga yuborishda repository bu vaqtlarni UTC'ga aylantiradi.
DateRange monthRangeOf(DateTime moment) {
  final local = moment.toLocal();
  return (
    start: DateTime(local.year, local.month),
    // 12-oydan keyin 13-oy bo'lmaydi, lekin Dart `DateTime(2026, 13)` ni
    // o'zi `2027-01-01` ga aylantiradi.
    end: DateTime(local.year, local.month + 1),
  );
}
