// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_empty(_ r: Recorder) {
    let none: NSString.CompareOptions = []
    r.record("rawValue", Int(none.rawValue))
    r.record("equals_init_0", none == NSString.CompareOptions(rawValue: 0))
}
