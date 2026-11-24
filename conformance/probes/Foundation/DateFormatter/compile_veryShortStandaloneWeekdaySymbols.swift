// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_veryShortStandaloneWeekdaySymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.veryShortStandaloneWeekdaySymbols
    _ = path
    r.record("compiled", true)
}
