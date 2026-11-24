// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_dateStyle(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, DateFormatter.Style> = \DateFormatter.dateStyle
    _ = path
    r.record("compiled", true)
}
