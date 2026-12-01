// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_replaceOccurrences_int_two(_ r: Recorder) {
    let m = NSMutableString(string: "xYxYx")
    let v: Int = m.replaceOccurrences(of: "Y", with: "z", options: [], range: NSRange(location: 0, length: 5))
    r.record("count", v)
}
