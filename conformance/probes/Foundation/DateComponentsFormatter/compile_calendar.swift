// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_calendar(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateComponentsFormatter, Calendar?> = \DateComponentsFormatter.calendar
    _ = path
    r.record("compiled", true)
}
