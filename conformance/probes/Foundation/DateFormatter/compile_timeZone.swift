// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_timeZone(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, TimeZone?> = \DateFormatter.timeZone
    _ = path
    r.record("compiled", true)
}
