// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m7_setString(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abc")
    m.setString("xyz!")
    r.record("other", units(m))
    m.setString(m as String)
    r.record("itself", units(m))
    m.setString("")
    r.record("empty", units(m))
}
