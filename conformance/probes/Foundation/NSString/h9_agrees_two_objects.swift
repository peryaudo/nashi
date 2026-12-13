// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h9_agrees_two_objects(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("%@ and %@", "left", "right") as String
    let other = String(format: "%@ and %@", "left", "right")
    r.record("equal", result == other)
    r.record("result", result)
}
