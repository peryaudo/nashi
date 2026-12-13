// SPDX-License-Identifier: Apache-2.0
// R11: NSMutableIndexSet (2, 3) and (10, 1) archived, decoded, add(4).
import Foundation
import ProbeKit

private func IXK_r11_roundtrip_add_hex(_ d: Data) -> String {
    let digits = Array("0123456789abcdef")
    var s = ""
    for b in d { s.append(digits[Int(b >> 4)]); s.append(digits[Int(b & 15)]) }
    return s
}
private func IXK_r11_roundtrip_add_hexBytes(_ p: UnsafeRawPointer?, _ n: Int) -> String {
    guard let p = p, n > 0 else { return "" }
    return IXK_r11_roundtrip_add_hex(Data(bytes: p, count: n))
}
private func IXK_r11_roundtrip_add_pack(_ ranges: [(Int, Int)]) -> Data {
    var out = Data()
    func put(_ v: Int) {
        var u = UInt(bitPattern: v)
        while u >= 0x80 { out.append(UInt8(u & 0x7f) | 0x80); u >>= 7 }
        out.append(UInt8(u))
    }
    for (l, n) in ranges { put(l); put(n) }
    return out
}
private func IXK_r11_roundtrip_add_ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}
private func IXK_r11_roundtrip_add_build(_ ranges: [(Int, Int)]) -> NSMutableIndexSet {
    let m = NSMutableIndexSet()
    for (l, n) in ranges { m.add(in: NSRange(location: l, length: n)) }
    return m
}
func probe_Foundation_NSIndexSet_r11_roundtrip_add(_ r: Recorder) {
    let set = IXK_r11_roundtrip_add_build([(2, 3), (10, 1)])
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    r.record("archived", true)
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableIndexSet.self, NSIndexSet.self] as [AnyClass], from: data)
    guard let ns = decoded as? NSIndexSet else {
        r.record("decoded", false)
        return
    }
    r.record("decoded", true)
    r.record("mutable", ns.isKind(of: NSMutableIndexSet.self))
    r.record("count", ns.count)
    r.record("ranges", IXK_r11_roundtrip_add_ranges(ns))
    if let m = ns as? NSMutableIndexSet {
        m.add(4)
        r.record("after_add_count", m.count)
        r.record("after_add_ranges", IXK_r11_roundtrip_add_ranges(m))
    } else {
        r.record("cast_failed", true)
    }
}
