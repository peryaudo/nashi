# ICU in Nashi

Data and calendar code from Apple's ICU at the tag `VERSION` names. The calendar sources are
written in Swift from the C++ files they name and say what Nashi changed.
`LICENSE` is `icu/LICENSE` of the tag, unchanged: the Unicode License V3
(Unicode-3.0), with the ICU License of the versions up to 57.1 and the notices of components of
ICU that are not here. `THIRD_PARTY_NOTICES.md` records each file and its upstream files.

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it.

## What was taken

`LocaleData/unit/`, `LocaleData/rbnf/` and `LocaleData/locales/` hold the unmodified
`icu/icu4c/source/data/unit/`, `icu/icu4c/source/data/rbnf/` and
`icu/icu4c/source/data/locales/` directories from that tag (ADR-0197 and ADR-0241).
The unit resources hold patterns by width and plural category. RBNF resources
hold rules for spellout, ordinals and duration. The general locale resources include list
patterns and number symbols. The build uses the host ICU tools `genrb` and
`pkgdata` (`icu-devtools` on Ubuntu) to embed the three resource bundles in `libFoundation.so`.
The existing Swift toolchain ICU reads those bundles from memory (ADR-0199).

The Vietnamese and nine Hindu calendars of iOS (ADR-0083). In `Sources/FoundationInternationalization/`, from `icu/icu4c/source/i18n/`:

- `HinduAstronomy.swift`, from `astro.cpp` and `astro.h`: the functions of `CalendarAstronomer`
  the Hindu calendars call, their constants, and the tables of month starts and day corrections;
- `HinduCalendars.swift`, from `hinducal.cpp` and `hinducal.h`: the rules of each calendar and the
  tables of month starts of the solar ones;
- `VietnameseAstronomy.swift` uses the solar and lunar functions and tables from `astro.cpp`.
- `VietnameseCalendar.swift` uses the astronomical zone from `vietnamesecal.cpp`, the lunar
  month and year rules from `chnsecal.cpp` and Gregorian day conversions from `gregoimp.cpp`.
- `AppleCalendarEngine.swift` turns those rules into fields and instants using `calendar.cpp`,
  `unicode/calendar.h` and the overrides from `hinducal.cpp` and `chnsecal.cpp`.

## What is Nashi's own

In `Sources/Foundation/Calendar/Internationalization/`: `HinduSupport.swift`, which the files here
use (the conversion of a double to an `int32_t`, and the time zone, week data and weekend), and
`CalendarEngine.swift`, which `_CalendarICU` of swift-foundation drives and which uses the files
here.
