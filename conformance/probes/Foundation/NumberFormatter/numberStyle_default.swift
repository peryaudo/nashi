// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_numberStyle_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("rawValue", f.numberStyle.rawValue)
    r.record("isNone", f.numberStyle == .none)
}
