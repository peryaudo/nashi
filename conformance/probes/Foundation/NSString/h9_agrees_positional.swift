// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h9_agrees_positional(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("%2$@-%1$@ 100%%", "p", "q") as String
    let other = String(format: "%2$@-%1$@ 100%%", "p", "q")
    r.record("equal", result == other)
    r.record("result", result)
}
