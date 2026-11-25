// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_timeZone(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, TimeZone?> = \DateFormatter.timeZone
    // Builds only when the property is implicitly unwrapped: a plain optional needs an unwrap here.
    let unwrapped: (DateFormatter) -> TimeZone = { $0.timeZone }
    _ = (path, unwrapped)
    r.record("compiled", true)
}
