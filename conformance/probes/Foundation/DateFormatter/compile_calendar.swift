// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_calendar(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Calendar?> = \DateFormatter.calendar
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> Calendar = { $0.calendar }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
