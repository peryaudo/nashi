// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x6_mutable_as_argument(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let m = NSMutableString(string: "ab")
    m.append("c")
    let i = ns("abc")
    r.record("compare", cr(i.compare(m as String)))
    r.record("appending", i.appending(m as String))
    var d: [NSString: Int] = [:]
    d[m] = 7
    r.record("lookup", d[i] ?? -1)
}
