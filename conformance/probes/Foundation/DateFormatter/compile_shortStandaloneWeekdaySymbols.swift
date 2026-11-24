// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_shortStandaloneWeekdaySymbols(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, [String]?> = \DateFormatter.shortStandaloneWeekdaySymbols
    _ = path
    r.record("compiled", true)
}
