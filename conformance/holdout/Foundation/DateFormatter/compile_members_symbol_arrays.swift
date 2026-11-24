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
    r.record("count", paths.count)
}
