// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_copies_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "\u{1F600}")
    let frozen = m.copy() as! NSString
    m.setString("gone")
    r.record("copy_keeps", units(frozen))
    let base = ns("q")
    let mc = base.mutableCopy() as! NSMutableString
    mc.insert("?", at: 0)
    r.record("mutable_copy_changed", units(mc))
    r.record("original_kept", units(base))
    let mm = m.mutableCopy() as! NSMutableString
    r.record("mutable_of_mutable_distinct", mm !== m)
    r.record("mutable_of_mutable_equal", mm.isEqual(to: m as String))
    let forty = ns(String(repeating: "abcdefgh", count: 6))
    let fortyCopy = forty.copy() as AnyObject
    r.record("immutable_copy_identical", fortyCopy === forty)
    withExtendedLifetime([m, mm, forty]) {}
    withExtendedLifetime(fortyCopy) {}
}
