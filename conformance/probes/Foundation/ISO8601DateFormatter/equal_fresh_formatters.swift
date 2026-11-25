// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_equal_fresh_formatters(_ r: Recorder) {
    let a = ISO8601DateFormatter()
    let b = ISO8601DateFormatter()
    r.record("equal", a == b)
}
