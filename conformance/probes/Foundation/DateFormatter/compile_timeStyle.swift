// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_timeStyle(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, DateFormatter.Style> = \DateFormatter.timeStyle
    _ = path
    r.record("compiled", true)
}
