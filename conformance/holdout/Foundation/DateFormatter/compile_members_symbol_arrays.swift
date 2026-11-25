// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_members_symbol_arrays(_ r: Recorder) {
    let paths: [ReferenceWritableKeyPath<DateFormatter, [String]?>] = [
        \.weekdaySymbols, \.shortWeekdaySymbols, \.veryShortWeekdaySymbols,
        \.standaloneWeekdaySymbols, \.shortStandaloneWeekdaySymbols, \.veryShortStandaloneWeekdaySymbols,
        \.monthSymbols, \.shortMonthSymbols, \.veryShortMonthSymbols,
        \.standaloneMonthSymbols, \.shortStandaloneMonthSymbols, \.veryShortStandaloneMonthSymbols,
        \.quarterSymbols, \.shortQuarterSymbols, \.standaloneQuarterSymbols, \.shortStandaloneQuarterSymbols,
        \.eraSymbols, \.longEraSymbols,
    ]
    // These build only when the properties are implicitly unwrapped optionals.
    let unwrapped: [(DateFormatter) -> [String]] = [
        { $0.weekdaySymbols }, { $0.shortWeekdaySymbols }, { $0.veryShortWeekdaySymbols },
        { $0.standaloneWeekdaySymbols }, { $0.shortStandaloneWeekdaySymbols }, { $0.veryShortStandaloneWeekdaySymbols },
        { $0.monthSymbols }, { $0.shortMonthSymbols }, { $0.veryShortMonthSymbols },
        { $0.standaloneMonthSymbols }, { $0.shortStandaloneMonthSymbols }, { $0.veryShortStandaloneMonthSymbols },
        { $0.quarterSymbols }, { $0.shortQuarterSymbols }, { $0.standaloneQuarterSymbols }, { $0.shortStandaloneQuarterSymbols },
        { $0.eraSymbols }, { $0.longEraSymbols },
    ]
    _ = unwrapped
    r.record("count", paths.count)
}
