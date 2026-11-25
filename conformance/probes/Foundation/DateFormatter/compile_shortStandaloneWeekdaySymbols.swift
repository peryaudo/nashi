// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_shortStandaloneWeekdaySymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.shortStandaloneWeekdaySymbols
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> [String] = { $0.shortStandaloneWeekdaySymbols }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
