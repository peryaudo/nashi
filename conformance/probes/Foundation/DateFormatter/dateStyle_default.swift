// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateStyle_default(_ r: Recorder) {
    let f = DateFormatter()
    r.record("rawValue", f.dateStyle.rawValue)
    r.record("isNone", f.dateStyle == .none)
}
