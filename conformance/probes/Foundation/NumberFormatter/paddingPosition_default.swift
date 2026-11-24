// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("rawValue", f.paddingPosition.rawValue)
    r.record("isBeforePrefix", f.paddingPosition == .beforePrefix)
}
