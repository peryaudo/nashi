// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h8_positional_percent(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("%2$@-%1$@ 100%%", "x", "y")
    r.record("result", result as String)
}
