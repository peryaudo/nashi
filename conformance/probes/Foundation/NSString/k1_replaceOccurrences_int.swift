// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_replaceOccurrences_int(_ r: Recorder) {
    let m = NSMutableString(string: "aXa")
    let v: Int = m.replaceOccurrences(of: "a", with: "b", options: [], range: NSRange(location: 0, length: 3))
    r.record("count", v)
}
