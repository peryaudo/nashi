// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeStyle_default(_ r: Recorder) {
    let f = DateFormatter()
    r.record("rawValue", f.timeStyle.rawValue)
    r.record("isNone", f.timeStyle == .none)
}
