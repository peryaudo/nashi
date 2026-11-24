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
    _ = (behavior, context, calendar, locale, zone)
    r.record("count", styles.count + flags.count + dates.count + strings.count)
}
