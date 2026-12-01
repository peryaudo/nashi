// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k5_literal_forms(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a: NSString = "abc"
    let b: NSString = "\u{E9}"
    let c: NSString = "e\u{301}"
    r.record("string_literal", units(a))
    r.record("scalar_literal", units(b))
    r.record("cluster_literal", units(c))
}
