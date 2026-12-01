// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m11_inherited_members_after_changes_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let m = NSMutableString(string: "xy")
    m.append("zzy!")
    m.deleteCharacters(in: NSRange(location: 5, length: 1))
    let i = ns("xyzzy")
    r.record("length", m.length)
    r.record("range", rng(m.range(of: "zy")))
    r.record("uppercased", m.uppercased)
    r.record("hash_equal", m.hash == i.hash)
    r.record("isEqual", [m.isEqual(to: "xyzzy"), i.isEqual(m)])
}
