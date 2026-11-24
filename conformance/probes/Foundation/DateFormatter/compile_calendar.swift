// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_calendar(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Calendar?> = \DateFormatter.calendar
    _ = path
    r.record("compiled", true)
}
