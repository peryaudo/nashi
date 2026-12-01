// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x6_mutable_as_argument_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let m = NSMutableString(string: "")
    m.append("\u{E9}t\u{E9}")
    let i = ns("\u{E9}t\u{E9}")
    r.record("compare", cr(i.compare(m as String)))
    r.record("appending", u16(i.appending(m as String)))
    var d: [NSString: Int] = [:]
    d[m] = 7
    r.record("lookup", d[i] ?? -1)
}
