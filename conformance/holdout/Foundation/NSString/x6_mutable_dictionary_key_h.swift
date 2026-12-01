// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x6_mutable_dictionary_key_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "xy")
    m.append("z")
    var d: [NSString: Int] = [:]
    d[m] = 9
    r.record("value", d[ns("xyz")] ?? -1)
}
