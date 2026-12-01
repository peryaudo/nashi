// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x6_mutable_dictionary_key(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "ab")
    m.append("c")
    var d: [NSString: Int] = [:]
    d[m] = 3
    r.record("value", d[ns("abc")] ?? -1)
}
