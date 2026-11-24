// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_generatesCalendarDates(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Bool> = \DateFormatter.generatesCalendarDates
    _ = path
    r.record("compiled", true)
}
