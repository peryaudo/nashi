// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k5_literal_forms_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a: NSString = "x y"
    let b: NSString = "\u{1F600}"
    let c: NSString = "a\u{308}"
    r.record("string_literal", units(a))
    r.record("scalar_literal", units(b))
    r.record("cluster_literal", units(c))
}
