// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_defaultDate(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Date?> = \DateFormatter.defaultDate
    _ = path
    r.record("compiled", true)
}
