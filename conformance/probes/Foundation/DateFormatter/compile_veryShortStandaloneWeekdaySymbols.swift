// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_veryShortStandaloneWeekdaySymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.veryShortStandaloneWeekdaySymbols
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> [String] = { $0.veryShortStandaloneWeekdaySymbols }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
