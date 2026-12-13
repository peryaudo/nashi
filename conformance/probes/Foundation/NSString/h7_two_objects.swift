// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h7_two_objects(_ r: Recorder) {
    let result = NSString.localizedStringWithFormat("%@ and %@", "a", "b")
    r.record("result", result as String)
}
