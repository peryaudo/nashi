// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("rawValue", f.roundingMode.rawValue)
    r.record("isHalfEven", f.roundingMode == .halfEven)
}
