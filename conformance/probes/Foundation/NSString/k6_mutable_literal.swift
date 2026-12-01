// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k6_mutable_literal(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m: NSMutableString = "abc"
    r.record("before", units(m))
    m.append("d")
    r.record("after", units(m))
}
