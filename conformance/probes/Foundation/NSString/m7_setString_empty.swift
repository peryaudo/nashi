// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m7_setString_empty(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abc")
    m.setString("")
    r.record("units", units(m))
}
