// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x6_appending_mutable(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "x")
    m.append("y")
    r.record("value", ns("w").appending(m as String))
}
