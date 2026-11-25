// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_timeZone(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<ISO8601DateFormatter, TimeZone?> = \ISO8601DateFormatter.timeZone
    _ = path
    r.record("compiled", true)
}
