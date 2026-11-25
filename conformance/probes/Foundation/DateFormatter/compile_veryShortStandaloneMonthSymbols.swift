// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_veryShortStandaloneMonthSymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.veryShortStandaloneMonthSymbols
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> [String] = { $0.veryShortStandaloneMonthSymbols }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
