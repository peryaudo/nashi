// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_mutableCopy_changes_alone_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let base = ns("hello")
    let mc = base.mutableCopy() as! NSMutableString
    mc.append("?")
    r.record("copy", units(mc))
    r.record("original", units(base))
}
