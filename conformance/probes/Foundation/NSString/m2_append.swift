// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m2_append(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString()
    m.append("ab")
    r.record("to_empty", units(m))
    m.append("cd")
    r.record("twice", units(m))
    m.append("")
    r.record("empty_argument", units(m))
    m.append(m as String)
    r.record("own_content", units(m))
}
