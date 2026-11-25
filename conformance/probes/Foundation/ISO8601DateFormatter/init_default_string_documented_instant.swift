// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_init_default_string_documented_instant(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    r.record("text", f.string(from: Date(timeIntervalSinceReferenceDate: 487526400)))  // 2016-06-13T16:00:00Z
}
