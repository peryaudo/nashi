// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_dateFormat(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, String?> = \DateFormatter.dateFormat
    _ = path
    r.record("compiled", true)
}
