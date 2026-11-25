// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_members_properties(_ r: Recorder) {
    let styles: [ReferenceWritableKeyPath<DateFormatter, DateFormatter.Style>] = [\.dateStyle, \.timeStyle]
    let flags: [ReferenceWritableKeyPath<DateFormatter, Bool>] = [\.isLenient, \.doesRelativeDateFormatting, \.generatesCalendarDates]
    let dates: [ReferenceWritableKeyPath<DateFormatter, Date?>] = [\.defaultDate, \.twoDigitStartDate, \.gregorianStartDate]
    let strings: [ReferenceWritableKeyPath<DateFormatter, String?>] = [\.dateFormat, \.amSymbol, \.pmSymbol]
    let behavior: ReferenceWritableKeyPath<DateFormatter, DateFormatter.Behavior> = \.formatterBehavior
    let context: ReferenceWritableKeyPath<DateFormatter, Formatter.Context> = \.formattingContext
    let calendar: ReferenceWritableKeyPath<DateFormatter, Calendar?> = \.calendar
    let locale: ReferenceWritableKeyPath<DateFormatter, Locale?> = \.locale
    let zone: ReferenceWritableKeyPath<DateFormatter, TimeZone?> = \.timeZone
    // These build only when the properties are implicitly unwrapped optionals.
    let unwrappedStrings: [(DateFormatter) -> String] = [{ $0.dateFormat }, { $0.amSymbol }, { $0.pmSymbol }]
    let unwrappedCalendar: (DateFormatter) -> Calendar = { $0.calendar }
    let unwrappedLocale: (DateFormatter) -> Locale = { $0.locale }
    let unwrappedZone: (DateFormatter) -> TimeZone = { $0.timeZone }
    _ = (behavior, context, calendar, locale, zone)
    _ = (unwrappedStrings, unwrappedCalendar, unwrappedLocale, unwrappedZone)
    r.record("count", styles.count + flags.count + dates.count + strings.count)
}
